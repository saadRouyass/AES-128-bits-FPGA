library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ShiftRow is
    port (
        clk       : in  std_logic;
        IN_State  : in  std_logic_vector(127 downto 0);
        OUT_State : out std_logic_vector(127 downto 0)
    );
end entity;

architecture Structural of ShiftRow is

    -- Internal signals for each byte
    signal b0, b1, b2, b3, b4, b5, b6, b7 : std_logic_vector(7 downto 0);
    signal b8, b9, b10, b11, b12, b13, b14, b15 : std_logic_vector(7 downto 0);

begin

    
    b0  <= IN_State(127 downto 120);
    b1  <= IN_State(119 downto 112);
    b2  <= IN_State(111 downto 104);
    b3  <= IN_State(103 downto 96);
    b4  <= IN_State(95 downto 88);
    b5  <= IN_State(87 downto 80);
    b6  <= IN_State(79 downto 72);
    b7  <= IN_State(71 downto 64);
    b8  <= IN_State(63 downto 56);
    b9  <= IN_State(55 downto 48);
    b10 <= IN_State(47 downto 40);
    b11 <= IN_State(39 downto 32);
    b12 <= IN_State(31 downto 24);
    b13 <= IN_State(23 downto 16);
    b14 <= IN_State(15 downto 8);
    b15 <= IN_State(7 downto 0);

    -- Apply ShiftRow permutation
    OUT_State <= b0  & b5  & b10 & b15 &
                 b4  & b9  & b14 & b3  &
                 b8  & b13 & b2  & b7  &
                 b12 & b1  & b6  & b11;

end architecture Structural;
