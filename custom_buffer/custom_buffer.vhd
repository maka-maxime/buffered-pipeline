library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

library work;
use work.helper.all;

entity custom_buffer is
  generic (
    PIXEL_SIZE : integer := 24;
    EMPTY_SIZE : integer := 2;
    HORIZONTAL_RES : integer := 1920;
    VERTICAL_RES : integer := 1080;
    BORDER_WIDTH : integer := 500
  );
  port (
    main_clock : in std_logic;
    main_reset : in std_logic;
    din_valid : in std_logic;
    din_ready : out std_logic;
    din_data : in std_logic_vector(PIXEL_SIZE-1 downto 0);
    din_empty : in std_logic_vector(EMPTY_SIZE-1 downto 0);
    din_startofpacket : in std_logic;
    din_endofpacket : in std_logic;
    dout_valid : out std_logic;
    dout_ready : in std_logic;
    dout_data : out std_logic_vector(PIXEL_SIZE-1 downto 0);
    dout_empty : out std_logic_vector(EMPTY_SIZE-1 downto 0);
    dout_startofpacket: out std_logic;
    dout_endofpacket : out std_logic
  );
end entity;

architecture arch of custom_buffer is
  constant WORD_LENGTH : integer := 2**clog2(PIXEL_SIZE);
  constant WORD_COUNT : integer := 2**clog2(HORIZONTAL_RES);

  constant CTRL_PACKET_0 : std_logic_vector(7 downto 0) := x"0F"; -- 8'hF
  constant CTRL_PACKET_1 : std_logic_vector(7 downto 0) := x"00"; -- 8'd0
  constant CTRL_PACKET_2 : std_logic_vector(7 downto 0) := x"07"; -- 8'd7
  constant CTRL_PACKET_3 : std_logic_vector(7 downto 0) := x"08"; -- 8'd8
  constant CTRL_PACKET_4 : std_logic_vector(7 downto 0) := x"00"; -- 8'd0
  constant CTRL_PACKET_5 : std_logic_vector(7 downto 0) := x"00"; -- 8'd0
  constant CTRL_PACKET_6 : std_logic_vector(7 downto 0) := x"04"; -- 8'd4
  constant CTRL_PACKET_7 : std_logic_vector(7 downto 0) := x"03"; -- 8'd3
  constant CTRL_PACKET_8 : std_logic_vector(7 downto 0) := x"08"; -- 8'd8
  constant CTRL_PACKET_9 : std_logic_vector(7 downto 0) := x"00"; -- 8'b0000

  signal raw_data : std_logic_vector(PIXEL_SIZE-1 downto 0);
  signal raw_startofpacket : std_logic;
  signal raw_endofpacket : std_logic;
  signal raw_empty : std_logic_vector(EMPTY_SIZE-1 downto 0);
  signal raw_valid : std_logic;
  signal raw_ready : std_logic;

  signal ram_read_addr : std_logic_vector(10 downto 0);
  signal ram_read_data : std_logic_vector(WORD_LENGTH-1 downto 0);
  signal ram_write_addr : std_logic_vector(10 downto 0);
  signal ram_write_data : std_logic_vector(WORD_LENGTH-1 downto 0);

  signal greyscale : std_logic_vector(7 downto 0);
  signal greyscale_24 : std_logic_vector(PIXEL_SIZE-1 downto 0);
  signal buffered_data : std_logic_vector(WORD_LENGTH-1 downto 0);
  signal processed_data : std_logic_vector(WORD_LENGTH-1 downto 0);

  type to_raw_state is (
    STATE_0_DISCARD_PACKET,
    STATE_1_START_CONVERT_TO_RAW,
    STATE_2_CONVERT_TO_RAW
  );
  
  type to_vip_state is (
    STATE_0_CREATE_CTRL_PACKET,
    STATE_1_START_CONVERT_TO_VIP,
    STATE_2_CONVERT_TO_VIP
  );
  
  signal s_vip_to_raw : to_raw_state;
  signal ns_vip_to_raw : to_raw_state;
  signal s_raw_to_vip : to_vip_state;
  signal ns_raw_to_vip : to_vip_state;

  signal r_raw_data : std_logic_vector(PIXEL_SIZE-1 downto 0);
  signal r_raw_startofpacket : std_logic;
  signal r_raw_endofpacket : std_logic;
  signal r_raw_empty : std_logic_vector(EMPTY_SIZE-1 downto 0);
  signal r_raw_valid : std_logic;

  signal r_vip_data : std_logic_vector(PIXEL_SIZE-1 downto 0);
  signal r_vip_startofpacket : std_logic;
  signal r_vip_endofpacket : std_logic;
  signal r_vip_empty : std_logic_vector(EMPTY_SIZE-1 downto 0);
  signal r_vip_valid : std_logic;

  signal incoming_vip_packet_is_frame_data : std_logic;
  signal ctrl_packet_data : std_logic_vector(PIXEL_SIZE-1 downto 0);
  signal ctrl_packet_counter : unsigned(3 downto 0);
  signal pixel_index: integer range 0 to HORIZONTAL_RES-1;
  signal pixel_line: integer range 0 to VERTICAL_RES-1;

begin
  buffer_0: line_buffer
  generic map (
    WORD_LENGTH => 32,
    WORD_COUNT => 2048,
    ADDR_LENGTH => 11
  )
  port map(
    clock => main_clock,
    write_enable => '1',
    write_address => ram_write_addr,
    write_data => ram_write_data,
    read_address => ram_read_addr,
    read_data => ram_read_data
  );

  ----------- VIP TO RAW STREAM -----------
  raw_data <= r_raw_data;
  raw_startofpacket <= r_raw_startofpacket;
  raw_endofpacket <= r_raw_endofpacket;
  raw_empty <= r_raw_empty;
  raw_valid <= r_raw_valid;

  process(main_clock)
  begin
    if rising_edge(main_clock) then
      if main_reset = '1' then
        s_vip_to_raw <= STATE_0_DISCARD_PACKET;
      else
        s_vip_to_raw <= ns_vip_to_raw;
      end if;
    end if;
  end process;

  process(s_vip_to_raw, incoming_vip_packet_is_frame_data, r_raw_valid, raw_ready, din_valid, din_endofpacket)
  begin
    case s_vip_to_raw is
    when STATE_0_DISCARD_PACKET =>
      if incoming_vip_packet_is_frame_data = '1' then
        ns_vip_to_raw <= STATE_1_START_CONVERT_TO_RAW;
      else
        ns_vip_to_raw <= STATE_0_DISCARD_PACKET;
      end if;
    when STATE_1_START_CONVERT_TO_RAW =>
      if (((r_raw_valid = '0') or (raw_ready = '1')) and (din_valid = '1')) then
        ns_vip_to_raw <= STATE_2_CONVERT_TO_RAW;
      else
        ns_vip_to_raw <= STATE_1_START_CONVERT_TO_RAW;
      end if;
    when STATE_2_CONVERT_TO_RAW =>
      if (((r_raw_valid = '0') or (raw_ready = '1')) and
      (din_endofpacket = '1') and (din_valid = '1')) then
        ns_vip_to_raw <= STATE_0_DISCARD_PACKET;
      else
        ns_vip_to_raw <= STATE_2_CONVERT_TO_RAW;
      end if;
    end case;
  end process;

  process(main_clock)
  begin
    if rising_edge(main_clock) then
      if main_reset = '1' then
        r_raw_data <= (others => '0');
        r_raw_startofpacket <= '0';
        r_raw_endofpacket <= '0';
        r_raw_empty <= (others => '0');
        r_raw_valid <= '0';
      else
        if (s_vip_to_raw = STATE_1_START_CONVERT_TO_RAW) and
        ((r_raw_valid = '0') or (raw_ready = '1')) then
          r_raw_data <= din_data;
          r_raw_startofpacket <= '1';
          r_raw_endofpacket <= din_endofpacket;
          r_raw_empty <= din_empty;
          r_raw_valid <= din_valid;
        elsif (s_vip_to_raw = STATE_2_CONVERT_TO_RAW) and
        ((r_raw_valid = '0') or (raw_ready = '1')) then
          r_raw_data <= din_data;
          r_raw_startofpacket <= '0';
          r_raw_endofpacket <= din_endofpacket;
          r_raw_empty <= din_empty;
          r_raw_valid <= din_valid;
        elsif (raw_ready = '1') then
          r_raw_valid <= '0';
        end if;
      end if;
    end if;
  end process;

  din_ready <= '1' when (s_vip_to_raw = STATE_0_DISCARD_PACKET) else '1' when
    ((r_raw_valid = '0') or (raw_ready = '1')) else '0';
  incoming_vip_packet_is_frame_data <= '1' when (din_valid = '1'
    and din_startofpacket = '1'
    and din_data = std_logic_vector(to_unsigned(0,din_data'length)))
  else '0';

  ----------- PROCESS PIXEL HERE -----------
  process(main_clock, main_reset)
  begin
    if main_reset = '1' then
      pixel_index <= 0;
      pixel_line  <= 0;

    elsif rising_edge(main_clock) then
      if raw_ready = '1' and raw_valid = '1' then
        if pixel_index = HORIZONTAL_RES-1 then
          pixel_index <= 0;

          if pixel_line = VERTICAL_RES-1 then
            pixel_line <= 0;
          else
            pixel_line <= pixel_line + 1;
          end if;

        else
          pixel_index <= pixel_index + 1;
        end if;
      end if;
    end if;
  end process;
  
  process(main_clock)
  begin
    if rising_edge(main_clock) then
      if raw_ready = '1' and raw_valid = '1' then
        if pixel_line /= 0 then
          ram_read_addr <= std_logic_vector(to_unsigned(pixel_index, 11));
          buffered_data <= ram_read_data;
        else
          buffered_data <= (WORD_LENGTH-1 downto 0 => '0');
        end if;
        ram_write_addr <= std_logic_vector(to_unsigned(pixel_index, 11));
        if ((pixel_line >= BORDER_WIDTH) and (pixel_line < VERTICAL_RES-BORDER_WIDTH-1))
        and ((pixel_index >= BORDER_WIDTH) and (pixel_index < HORIZONTAL_RES-BORDER_WIDTH-1))
        then
          ram_write_data <= (WORD_LENGTH-1 downto PIXEL_SIZE => '0') & raw_data(PIXEL_SIZE-1 downto 0);
        else
          ram_write_data <= (WORD_LENGTH-1 downto PIXEL_SIZE => '0') & greyscale_24(PIXEL_SIZE-1 downto 0);
          end if;
      end if;
    end if;
  end process;

  greyscale <= std_logic_vector(
      to_unsigned(
         (299 * to_integer(unsigned(raw_data(23 downto 16))) +
          587 * to_integer(unsigned(raw_data(15 downto  8))) +
          114 * to_integer(unsigned(raw_data( 7 downto  0)))) / 1000,
      8)
    );
  greyscale_24 <= greyscale & greyscale & greyscale;
  processed_data <= (WORD_LENGTH-1 downto PIXEL_SIZE => '0') & buffered_data(PIXEL_SIZE-1 downto 0);

  ----------- RAW TO VIP STREAM -----------
  dout_data <= r_vip_data;
  dout_startofpacket <= r_vip_startofpacket;
  dout_endofpacket <= r_vip_endofpacket;
  dout_empty <= r_vip_empty;
  dout_valid <= r_vip_valid;

  process(main_clock)
  begin
    if rising_edge(main_clock) then
      if main_reset = '1' then
        s_raw_to_vip <= STATE_0_CREATE_CTRL_PACKET;
      else
        s_raw_to_vip <= ns_raw_to_vip;
      end if;
    end if;
  end process;

  process(s_raw_to_vip, r_vip_valid, dout_ready, raw_endofpacket, raw_valid, ctrl_packet_counter)
  begin
    case s_raw_to_vip is
    when STATE_0_CREATE_CTRL_PACKET =>
      if ((r_vip_valid = '0') or (dout_ready = '1'))
      and (ctrl_packet_counter = "0011") then
        ns_raw_to_vip <= STATE_1_START_CONVERT_TO_VIP;
      else
        ns_raw_to_vip <= STATE_0_CREATE_CTRL_PACKET;
      end if;
    when STATE_1_START_CONVERT_TO_VIP =>
      if (r_vip_valid = '0') or (dout_ready = '1') then
        ns_raw_to_vip <= STATE_2_CONVERT_TO_VIP;
      else
        ns_raw_to_vip <= STATE_1_START_CONVERT_TO_VIP;
      end if;
    when STATE_2_CONVERT_TO_VIP =>
      if ((r_vip_valid = '0') or (dout_ready = '1'))
      and (raw_endofpacket = '1') and (raw_valid = '1')
      then
        ns_raw_to_vip <= STATE_0_CREATE_CTRL_PACKET;
      else
        ns_raw_to_vip <= STATE_2_CONVERT_TO_VIP;
      end if;
    end case;
  end process;

  process(main_clock)
  begin
    if rising_edge(main_clock) then
      if main_reset = '1' then
        r_vip_data <= (others => '0');
        r_vip_startofpacket <= '0';
        r_vip_endofpacket <= '0';
        r_vip_empty <= (others => '0');
        r_vip_valid <= '0';
      else
        if (s_raw_to_vip = STATE_0_CREATE_CTRL_PACKET)
        and ((r_vip_valid = '0') or (dout_ready = '1'))
        then
          r_vip_data <= ctrl_packet_data;
          if (ctrl_packet_counter = "0000") then
            r_vip_startofpacket <= '1';
          else
            r_vip_startofpacket <= '0';
          end if;
          if (ctrl_packet_counter = "0011") then
            r_vip_endofpacket <= '1';
          else
            r_vip_endofpacket <= '0';
          end if;
          r_vip_empty <= (others => '0');
          r_vip_valid <= '1';
        elsif (s_raw_to_vip = STATE_1_START_CONVERT_TO_VIP)
        and ((r_vip_valid = '0') or (dout_ready = '1'))
        then
          r_vip_data <= (others => '0');
          r_vip_startofpacket <= '1';
          r_vip_endofpacket <= '0';
          r_vip_empty <= (others => '0');
          r_vip_valid <= '1';
        elsif (s_raw_to_vip = STATE_2_CONVERT_TO_VIP)
        and ((r_vip_valid = '0') or (dout_ready = '1'))
        then
          r_vip_data <= processed_data(PIXEL_SIZE-1 downto 0);
          r_vip_startofpacket <= '0';
          r_vip_endofpacket <= raw_endofpacket;
          r_vip_empty <= raw_empty;
          r_vip_valid <= raw_valid;
        elsif (dout_ready = '1') then
          r_vip_valid <= '0';
        end if;
      end if;
    end if;
  end process;

  process(main_clock)
  begin
    if rising_edge(main_clock) then
      if main_reset = '1' then
        ctrl_packet_counter <= (others => '0');
      elsif (s_raw_to_vip = STATE_0_CREATE_CTRL_PACKET)
      and ((r_vip_valid = '0') or (dout_ready = '1'))
      then
        ctrl_packet_counter <= ctrl_packet_counter + 1;
      elsif (s_raw_to_vip /= STATE_0_CREATE_CTRL_PACKET)
      then
        ctrl_packet_counter <= (others => '0');
      end if;
    end if;
  end process;

  raw_ready <= '1' when (s_raw_to_vip = STATE_2_CONVERT_TO_VIP) and ((r_vip_valid = '0') or (dout_ready = '1')) else '0';
  with ctrl_packet_counter select
  ctrl_packet_data <=
  zext8(PIXEL_SIZE, CTRL_PACKET_0) when "0000", -- zero-extend of 1st byte
  CTRL_PACKET_3 & CTRL_PACKET_2 & CTRL_PACKET_1 when "0001",
  CTRL_PACKET_6 & CTRL_PACKET_5 & CTRL_PACKET_4 when "0010",
  CTRL_PACKET_9 & CTRL_PACKET_8 & CTRL_PACKET_7 when others;
end arch;