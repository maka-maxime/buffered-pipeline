library IEEE;
use IEEE.std_logic_1164.all;

entity i2c_interface is
  port (
    i2c_sda_in : inout std_logic;
    i2c_scl_in : inout std_logic;
    i2c_sda_oe : in std_logic;
    i2c_scl_oe : in std_logic;
    i2c_sda : inout std_logic;
    i2c_scl : inout std_logic
  );
end i2c_interface;

ARCHITECTURE arch OF i2c_interface IS
BEGIN
  i2c_scl_in <= i2c_scl;
  i2c_scl <= '0' when i2c_scl_oe = '1' else 'Z';
  i2c_sda_in <= i2c_sda;
  i2c_sda <= '0' when i2c_sda_oe = '1' else 'Z';
END arch;