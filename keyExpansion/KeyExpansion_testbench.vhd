library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;

entity tb_KeyExpansion is
end tb_KeyExpansion;

architecture sim of tb_KeyExpansion is


    signal clk        : std_logic := '0';
    signal reset      : std_logic := '1';
    signal key_exp_en : std_logic := '0';
    signal key_in     : std_logic_vector(127 downto 0);
    signal round_key  : std_logic_vector(127 downto 0);


    constant clk_period : time := 20 ns;


    component KeyExpansion
        port (
            clk        : in  std_logic;
            reset      : in  std_logic;
            key_exp_en : in  std_logic;
            key_in     : in  std_logic_vector(127 downto 0);
            round_key  : out std_logic_vector(127 downto 0)
        );
    end component;

begin

    clk_process : process
    begin
        while true loop
            clk <= '0';
            wait for clk_period / 2;
            clk <= '1';
            wait for clk_period / 2;
        end loop;
    end process;

    DUT : KeyExpansion
        port map (
            clk        => clk,
            reset      => reset,
            key_exp_en => key_exp_en,
            key_in     => key_in,
            round_key  => round_key
        );

    stim_proc : process
        variable L : line;
    begin

        wait for 100 ns;
        reset <= '0';


        key_in <= x"2B7E151628AED2A6ABF7158809CF4F3C";
        key_exp_en <= '1';


        for i in 0 to 10 loop
            wait until rising_edge(clk);
            write(L, string'("Round "));
            write(L, i);
            write(L, string'(" key = "));
            
            writeline(output, L);
        end loop;


        wait for 100 ns;
        assert false report "Simulation finished" severity failure;
    end process;

end sim;
