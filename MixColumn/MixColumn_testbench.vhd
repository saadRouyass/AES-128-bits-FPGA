library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MixColumns_tb is
end MixColumns_tb;

architecture Behavioral of MixColumns_tb is

    -- Inputs to MixColumns (one column at a time)
    signal E0, E1, E2, E3 : std_logic_vector(7 downto 0);
    -- Outputs from MixColumns
    signal S0, S1, S2, S3 : std_logic_vector(7 downto 0);

begin
    -- Instantiate MixColumns
    UUT: entity work.MixColumns
        port map (
            E0 => E0,
            E1 => E1,
            E2 => E2,
            E3 => E3,
            S0 => S0,
            S1 => S1,
            S2 => S2,
            S3 => S3
        );

    -- Test process
    process
        -- Array for the 16-byte input state
        type state_array is array(0 to 15) of std_logic_vector(7 downto 0);
			 constant S_in : state_array := (
				 x"63", x"53", x"E0", x"8C",
				 x"09", x"60", x"E1", x"04",
				 x"CD", x"70", x"B7", x"51",
				 x"BA", x"CA", x"D0", x"E7"
			);
        variable col : integer;
    begin
        -- Apply MixColumns column by column
        for col in 0 to 3 loop
            E0 <= S_in(col*4 + 0);
            E1 <= S_in(col*4 + 1);
            E2 <= S_in(col*4 + 2);
            E3 <= S_in(col*4 + 3);
            wait for 10 ns;  -- small delay to allow outputs to settle
        end loop;

        wait;  -- Stop simulation
    end process;

end Behavioral;
