library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_AddRoundKey is
end entity;

architecture sim of tb_AddRoundKey is

    
    signal KeyRound       : STD_LOGIC_VECTOR(127 downto 0);
    signal IN_AddRoundKey : STD_LOGIC_VECTOR(127 downto 0);
    signal OUT_AddRoundKey: STD_LOGIC_VECTOR(127 downto 0);

begin
    
    UUT: entity work.AddRoundKey
        port map (
            KeyRound        => KeyRound,
            IN_AddRoundKey  => IN_AddRoundKey,
            OUT_AddRoundKey => OUT_AddRoundKey
        );


    process
    begin   
   
        KeyRound       <= x"2b7e151628aed2a6abf7158809cf4f3c";
        IN_AddRoundKey <= x"3243f6a8885a308d313198a2e0370734";
        wait for 10 ns; 

        wait;
    end process;
end architecture sim;
