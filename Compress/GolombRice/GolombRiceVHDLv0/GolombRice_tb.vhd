----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.03.2026 14:52:28
-- Design Name: 
-- Module Name: GolombRice_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------
library IEEE;
use std.textio.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.std_logic_textio.all; -- Crucial para hwrite y write
----------------------------------------------------------------------------------
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

-- close_sim
-- reset_simulation
-- launch_simulation
-- relaunch_sim
-- set_property FILE_TYPE {VHDL 2008} [get_files GolombRice_tb.vhd]
----------------------------------------------------------------------------------
entity GolombRice_tb is
    generic (
        NWdat: integer := 8;
        NKx  : integer := 2);
--  Port ( );
end GolombRice_tb;
----------------------------------------------------------------------------------
architecture Behavioral of GolombRice_tb is
----------------------------------------------------------------------------------
-- constants
----------------------------------------------------------------------------------
constant clk_period : time := 10 ns;        -- Clock period definitions
----------------------------------------------------------------------------------
-- components
----------------------------------------------------------------------------------
component GolombRice is
    Port ( clk  : in  STD_LOGIC := '0';
           Reset: in  STD_LOGIC := '0';
           Start: in  STD_LOGIC := '0';
           Done : out STD_LOGIC;
           Kx   : in  STD_LOGIC_VECTOR((NKx-1) downto 0); 
           Datin: in  STD_LOGIC_VECTOR((NWdat-1) downto 0);
           valid: out std_logic;
           Dout : out STD_LOGIC_VECTOR((NWdat+2) downto 0));
end component GolombRice;
----------------------------------------------------------------------------------
-- Signals
----------------------------------------------------------------------------------
signal clk  : STD_LOGIC := '0';      -- Control signals
signal Reset: STD_LOGIC := '0';
signal Start: STD_LOGIC := '0';
signal Done : STD_LOGIC;
signal Kx   : STD_LOGIC_VECTOR ((NKx-1) downto 0) := (others => '0'); 
signal Datin: STD_LOGIC_VECTOR ((NWdat-1) downto 0) := (others => '0');
signal valid: std_logic;
signal Dout : STD_LOGIC_VECTOR ((NWdat+2) downto 0);
----------------------------------------------------------------------------------
-- Función para convertir vector a string (Binario)
----------------------------------------------------------------------------------
function vec_to_str(vec : std_logic_vector) return string is
    variable result : string(1 to vec'length);
begin
    for i in vec'range loop
        if vec(i) = '1' then
            result(vec'length - i) := '1';
        else
            result(vec'length - i) := '0';
        end if;
    end loop;
    return result;
end function;
----------------------------------------------------------------------------------
begin
----------------------------------------------------------------------------------
-- Instancia del método de GolombRice
----------------------------------------------------------------------------------
--uut: entity work.GolombRice(
    --generic map (NWdat => NWdat, NKx => NKx)
uut: GolombRice port map(
        clk   => clk,
        Reset => Reset,
        Start => Start,
        Done  => Done,
        Kx    => Kx, 
        Datin => Datin,
        valid => valid,
        Dout  => Dout);
----------------------------------------------------------------------------------
   -- Clock process definitions
----------------------------------------------------------------------------------
clk_process :process
begin
    clk <= '0';
    wait for clk_period/2;
    clk <= '1';
    wait for clk_period/2;
end process;
----------------------------------------------------------------------------------
-- Proceso de Estímulos
----------------------------------------------------------------------------------
stim_proc: process
begin
    Kx <= "11";
    Reset <= '1';   Start <= '0';   wait for 20 ns;
    Reset <= '0'; 
    for i in 0 to 255 loop
--        Start <= '1';   wait for 40 ns;
        --wait until falling_edge(clk);
        Datin <= std_logic_vector(to_unsigned(i, NWdat));
        Start <= '1';   wait for 10 ns;
        Start <= '0';
        wait until rising_edge(Done);
        report "(i=" & integer'image(i) & ") Datin[Hex] = 0x" & to_hstring(std_logic_vector(to_unsigned(i, NWdat))) &
               " | Data[Bin] = 0b" & vec_to_str(std_logic_vector(to_unsigned(i, NWdat))) &     
               " | Data[Dec] = " & integer'image(i);    
--        Start <= '0';   wait for 10 ns;
        wait for 10 ns;
    end loop;    

    Kx <= "10";
    for i in 0 to 255 loop
        --Start <= '1';   wait for 40 ns;
        --wait until falling_edge(clk);
        --Start <= '1';
        Datin <= std_logic_vector(to_unsigned(i, NWdat));
        Start <= '1';   wait for 10 ns;
        Start <= '0';
        wait until rising_edge(Done);
        report "(i=" & integer'image(i) & ") Datin[Hex] = 0x" & to_hstring(std_logic_vector(to_unsigned(i, NWdat))) &
               " | Data[Bin] = 0b" & vec_to_str(std_logic_vector(to_unsigned(i, NWdat))) &     
               " | Data[Dec] = " & integer'image(i);   
--        Start <= '0';   wait for 10 ns;
        wait for 10 ns;
    end loop; 
    wait;           
end process;
----------------------------------------------------------------------------------
end Behavioral;
----------------------------------------------------------------------------------