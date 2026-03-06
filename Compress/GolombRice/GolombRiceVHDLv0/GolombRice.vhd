----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.03.2026 16:44:11
-- Design Name: 
-- Module Name: GolombRice - Behavioral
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
use IEEE.NUMERIC_STD.ALL;
use IEEE.STD_LOGIC_1164.ALL;
----------------------------------------------------------------------------------
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;
----------------------------------------------------------------------------------
entity GolombRice is
    generic (
        NWdat: integer := 8;
        NKx  : integer := 2);
    Port ( clk  : in  STD_LOGIC := '0';
           Reset: in  STD_LOGIC := '0';
           Start: in  STD_LOGIC := '0';
           Done : out STD_LOGIC;
           Kx   : in  STD_LOGIC_VECTOR((NKx-1) downto 0) := (others => '0'); 
           Datin: in  STD_LOGIC_VECTOR((NWdat-1) downto 0) := (others => '0');
           valid: out std_logic;
           Dout : out STD_LOGIC_VECTOR((NWdat+2) downto 0));
end GolombRice;
----------------------------------------------------------------------------------
architecture Behavioral of GolombRice is
----------------------------------------------------------------------------------
-- signals
----------------------------------------------------------------------------------
--constant ZERO_COUNT : integer := NWdat - NKx;
constant Cx0 : integer := 2 ** (NKx + 1);
signal Kint: integer range 0 to NKx := 0;
signal Mx  : integer range 0 to Cx0 := 0;
signal Qx  : STD_LOGIC_VECTOR((NWdat-1) downto 0) := (others => '0'); 
signal Rx  : STD_LOGIC_VECTOR((NWdat+2) downto 0) := (others => '0');
signal Test: STD_LOGIC_VECTOR((NWdat-1) downto 0) := (others => '0');
type state_type is (IDLE, UNARY, FINISH);       -- IDLE, UNARY, BINARY, FINISH
signal state : state_type := IDLE;
----------------------------------------------------------------------------------
begin
----------------------------------------------------------------------------------
Kint <= to_integer(unsigned(Kx));
Mx   <= 2 ** Kint;

GR: process(clk, Reset)
    variable Op  : integer range 0 to Cx0 := 0;
    variable Op2 : STD_LOGIC_VECTOR((NWdat-1) downto 0) := (others => '0');
    variable Op3 : STD_LOGIC_VECTOR((NWdat+2) downto 0) := (others => '0');
begin
    if (Reset = '1') then
        state <= IDLE;
        valid <= '0';
        done  <= '0';
        Dout  <= (others => '0');
    elsif rising_edge(clk) then

        case state is
            when IDLE =>
                valid <= '0';
                Done  <= '0';
                if (start = '1') then
                    Rx  <= std_logic_vector(to_unsigned(to_integer(unsigned(Datin)) mod Mx, Rx'length));
                    Qx  <= TO_STDLOGICVECTOR(to_bitvector(Datin) srl Kint);                                          
                    state <= UNARY;
                end if;

            when UNARY =>
                valid <= '1';
                Op  := to_integer(unsigned(Qx));
                --Test <= std_logic_vector(to_unsigned(Op, Test'length));
                if(Op > 1) then
                    Op2 := std_logic_vector(to_unsigned((2 ** Op) - 1, Op2'length));
                else
                    Op2 := std_logic_vector(to_unsigned(Op, Op2'length)); 
                end if;
                Op2 := Op2((NWdat-2) downto 0) & '0';
                --Test <= Op2; 
                Op3 := Op2((NWdat-1) downto 0) & "000";
                --Test <= Op3; 
                Dout  <= Op3 or Rx;
                state <= FINISH;

            when FINISH =>
                valid <= '0';
                done  <= '1';
                state <= IDLE;
        end case;
    end if;
end process;    
----------------------------------------------------------------------------------
end Behavioral;
----------------------------------------------------------------------------------