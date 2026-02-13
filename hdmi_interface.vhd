library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;

entity hdmi_interface is
  port (
    reset_n : in std_logic;
    pixel_clk: in std_logic;
    hdmi_d : out std_logic_vector(23 downto 0);
    hdmi_hs : out std_logic;
    hdmi_vs : out std_logic;
    hdmi_de : out std_logic
  );
end hdmi_interface;

architecture arch of hdmi_interface is
  component hdmi_buffer is
    port (
      alt_vip_cl_cvo_0_clocked_video_vid_data      : out std_logic_vector(23 downto 0);        -- alt_vip_cl_cvo_0_clocked_video.vid_data
      alt_vip_cl_cvo_0_clocked_video_underflow     : out std_logic;                            --                               .underflow
      alt_vip_cl_cvo_0_clocked_video_vid_datavalid : out std_logic;                            --                               .vid_datavalid
      alt_vip_cl_cvo_0_clocked_video_vid_v_sync    : out std_logic;                            --                               .vid_v_sync
      alt_vip_cl_cvo_0_clocked_video_vid_h_sync    : out std_logic;                            --                               .vid_h_sync
      alt_vip_cl_cvo_0_clocked_video_vid_f         : out std_logic;                            --                               .vid_f
      alt_vip_cl_cvo_0_clocked_video_vid_h         : out std_logic;                            --                               .vid_h
      alt_vip_cl_cvo_0_clocked_video_vid_v         : out std_logic;                            --                               .vid_v
      clk_clk                                      : in  std_logic                     := '0'; --                            clk.clk
      reset_reset_n                                : in  std_logic                     := '0'  --                          reset.reset_n
    );
  end component hdmi_buffer;
begin
  u0 : component hdmi_buffer
    port map (
      alt_vip_cl_cvo_0_clocked_video_vid_data => hdmi_d,
      alt_vip_cl_cvo_0_clocked_video_underflow => open,
      alt_vip_cl_cvo_0_clocked_video_vid_datavalid => hdmi_de,
      alt_vip_cl_cvo_0_clocked_video_vid_v_sync => hdmi_vs,
      alt_vip_cl_cvo_0_clocked_video_vid_h_sync => hdmi_hs,
      alt_vip_cl_cvo_0_clocked_video_vid_f => open,
      alt_vip_cl_cvo_0_clocked_video_vid_h => open,
      alt_vip_cl_cvo_0_clocked_video_vid_v => open,
      clk_clk => pixel_clk,
      reset_reset_n => reset_n
    );
end arch;