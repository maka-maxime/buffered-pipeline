library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package helper is
  function clog2(x: in integer) return integer;
  function ceil2(x: in integer) return integer;
  function zext8(width : natural; x : std_logic_vector(7 downto 0)) return std_logic_vector;

  component line_buffer is
  generic (
    WORD_LENGTH : integer := 32;
    WORD_COUNT : integer := 2048;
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
  end component;
end package helper;

package body helper is
  function clog2(x: in integer) return integer is
  variable i, value: integer;
  begin
    i := 0;
    value := x;
    while value /= 1 loop
    value := value - (value/2);
    i := i+1;
    end loop;
    return i;
  end function;

  function ceil2(x: in integer) return integer is -- This function obtains ceil(x/2)
  variable result: integer;
  begin
    if x rem 2 = 0 then -- even
      result:= x/2;
    else -- odd
      result:= 1 + (x/2);
    end if;
    return result;
  end function;
  
  function zext8(width : natural; x : std_logic_vector(7 downto 0)) return std_logic_vector is
  variable r : std_logic_vector(width-1 downto 0);
  begin
    r := (others => '0');
    r(7 downto 0) := x;
    return r;
  end function;
end package body helper;