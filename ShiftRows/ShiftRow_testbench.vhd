library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ShiftRow_tb is
-- Testbench n'a pas de ports
end entity;

architecture behavior of ShiftRow_tb is

    -- Déclaration des signaux pour connecter le DUT
    signal clk       : std_logic := '0';
    signal IN_State  : std_logic_vector(127 downto 0);
    signal OUT_State : std_logic_vector(127 downto 0);

    -- Fréquence d'horloge pour la simulation
    constant clk_period : time := 10 ns;

begin

    -- Instanciation du module ShiftRow
    DUT: entity work.ShiftRow
        port map (
            clk       => clk,
            IN_State  => IN_State,
            OUT_State => OUT_State
        );

    -- Génération de l'horloge
    clk_process : process
    begin
        while true loop
            clk <= '0';
            wait for clk_period / 2;
            clk <= '1';
            wait for clk_period / 2;
        end loop;
    end process;

    -- Stimuli pour tester ShiftRow
    stim_proc : process
    begin
        -- Test 1: valeur simple pour vérifier les rotations
        IN_State <= x"63cab7040953d051cd60e0e7ba70e18c"; -- b0=00, b1=01, ..., b15=0F
        wait for clk_period*2;

        -- Test 2: autre motif
        IN_State <= x"3243f6a8885a308d313198a2e0370734";
        wait for clk_period*2;

        -- Test 3: tous les octets à FF
        IN_State <= x"FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF";
        wait for clk_period*2;

        -- Fin de simulation
        wait;
    end process;

end architecture;
