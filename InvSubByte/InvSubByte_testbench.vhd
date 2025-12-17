library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_InvSubByte_RAM is
end tb_InvSubByte_RAM;

architecture sim of tb_InvSubByte_RAM is

    signal clk      : std_logic := '0';
    signal byte_in  : std_logic_vector(7 downto 0) := (others => '0');
    signal byte_out : std_logic_vector(7 downto 0);

    constant clk_period : time := 20 ns;

    ----------------------------------------------------------------
    -- DUT declaration
    ----------------------------------------------------------------
    component InvSubByte_RAM
        port (
            clk      : in  std_logic;
            byte_in  : in  std_logic_vector(7 downto 0);
            byte_out : out std_logic_vector(7 downto 0)
        );
    end component;

begin

    ----------------------------------------------------------------
    -- Clock generation (50 MHz)
    ----------------------------------------------------------------
    clk <= not clk after clk_period / 2;

    ----------------------------------------------------------------
    -- DUT instance
    ----------------------------------------------------------------
    DUT : InvSubByte_RAM
        port map (
            clk      => clk,
            byte_in  => byte_in,
            byte_out => byte_out
        );

    ----------------------------------------------------------------
    -- Stimulus process
    ----------------------------------------------------------------
    process
    begin
        -- Test vector 1
        byte_in <= x"63";     -- example byte
        wait for 40 ns;

        -- Test vector 2
        byte_in <= x"7C";
        wait for 40 ns;

        -- Test vector 3
        byte_in <= x"09";
        wait for 40 ns;

        -- Test vector 4
        byte_in <= x"FF";
        wait for 40 ns;

        -- Stop driving inputs
        wait;
    end process;

end sim;
