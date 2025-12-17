library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity AddRoundKey is
    port (
        KeyRound       : in  STD_LOGIC_VECTOR(127 downto 0);  -- round key
        IN_AddRoundKey : in  STD_LOGIC_VECTOR(127 downto 0);  -- Input 
        OUT_AddRoundKey: out STD_LOGIC_VECTOR(127 downto 0)   -- Output 
    );
end entity AddRoundKey;

architecture Behavioral of AddRoundKey is
begin
    
    OUT_AddRoundKey <= IN_AddRoundKey xor KeyRound;
	 
	 
end architecture Behavioral;