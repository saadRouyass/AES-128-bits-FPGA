library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_InvMixColumn is
-- Testbench has no ports
end tb_InvMixColumn;

architecture Behavioral of tb_InvMixColumn is

    component InvMixColumn is
        Port (
            data_in  : in  STD_LOGIC_VECTOR (127 downto 0);
            data_out : out STD_LOGIC_VECTOR (127 downto 0)
        );
    end component;

    signal data_in  : STD_LOGIC_VECTOR (127 downto 0) := (others => '0');
    signal data_out : STD_LOGIC_VECTOR (127 downto 0);

begin

    uut: InvMixColumn port map (
        data_in => data_in,
        data_out => data_out
    );

    stim_proc: process
    begin
        -- Test Case 1: Simple Identity check (not true identity, but checks math logic)
        -- Input representing 4 columns where only first byte is 1.
        
        -- Test Case 2: Standard NIST Vector (Inverse of a MixColumn operation)
        -- Let's take a known state.
        -- If Input to MixColumns was: d4 bf 5d 30 ...
        -- And Output was: 04 66 81 e5 ...
        -- Then Input to InvMixColumns should be: 04 66 81 e5 ...
        -- And Output should be: d4 bf 5d 30 ...
        
        -- Only testing the first column for brevity in comments, 
        -- but applying to full 128 bit width.
        -- Column 0: 04 66 81 e5 -> Should become D4 BF 5D 30
        
        data_in <= x"bd6e7c3df2b5779e0b61216e8b10b689";
        wait for 10 ns;
        
        -- Expected Output for first column (D4 BF 5D 30)
        -- Full expected: d4 bf 5d 30 e0 b4 52 ae b8 41 11 f1 1e 27 98 e5
        
        assert data_out = x"d4bf5d30e0b452aeb84111f11e2798e5"
        report "Test Failed: Standard Vector Mismatch" severity error;
        
        if data_out = x"d4bf5d30e0b452aeb84111f11e2798e5" then
            report "Test Passed: Output matches AES Inverse MixColumn Spec";
        end if;

        wait;
    end process;

end Behavioral;