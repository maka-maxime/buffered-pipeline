library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity line_buffer is
  generic (
    WORD_LENGTH : integer := 32;
    WORD_COUNT : integer := 2048;
 -- Address length is log2(2048) so 11.
    ADDR_LENGTH : integer := 11
  );
  port (
    clock : in std_logic := '1';
    write_enable : in std_logic := '0';
    write_address : in std_logic_vector (ADDR_LENGTH-1 downto 0);
    write_data : in std_logic_vector (WORD_LENGTH-1 downto 0);
    read_address : in std_logic_vector (ADDR_LENGTH-1 downto 0);
    read_data : out std_logic_vector (WORD_LENGTH-1 downto 0)
  );
end entity;

architecture arch of line_buffer is
  component fifo_ram is
  port (
		clock		: IN STD_LOGIC  := '1';
		data		: IN STD_LOGIC_VECTOR (31 DOWNTO 0);
		rdaddress		: IN STD_LOGIC_VECTOR (10 DOWNTO 0);
		wraddress		: IN STD_LOGIC_VECTOR (10 DOWNTO 0);
		wren		: IN STD_LOGIC  := '0';
		q		: OUT STD_LOGIC_VECTOR (31 DOWNTO 0)
	);
  end component;
begin
  fifo0 : fifo_ram
  port map(
  	clock => clock,
    wren => write_enable,
    wraddress => write_address,
    data => write_data,
    rdaddress => read_address,
    q => read_data
  );
end arch;