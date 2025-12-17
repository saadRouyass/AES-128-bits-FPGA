library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity InvSubByte_RAM is
    port (
        clk      : in  std_logic;
        byte_in  : in  std_logic_vector(7 downto 0);
        byte_out : out std_logic_vector(7 downto 0)
    );
end InvSubByte_RAM;

architecture rtl of InvSubByte_RAM is

    -- RAM signals
    signal ram_addr : std_logic_vector(8 downto 0);
    signal ram_q    : std_logic_vector(7 downto 0);


    component RAM
        port (
            address_a : in  std_logic_vector(8 downto 0);
            address_b : in  std_logic_vector(8 downto 0);
            clock     : in  std_logic;
            data_a    : in  std_logic_vector(7 downto 0);
            data_b    : in  std_logic_vector(7 downto 0);
            wren_a    : in  std_logic;
            wren_b    : in  std_logic;
            q_a       : out std_logic_vector(7 downto 0);
            q_b       : out std_logic_vector(7 downto 0)
        );
    end component;

begin


    ram_addr <= '1' & byte_in;


    SBOX_RAM : RAM
        port map (
            clock     => clk,
            address_a => ram_addr,
            address_b => (others => '0'),
            data_a    => (others => '0'),
            data_b    => (others => '0'),
            wren_a    => '0',
            wren_b    => '0',
            q_a       => ram_q,
            q_b       => open
        );


    process(clk)
    begin
        if rising_edge(clk) then
            byte_out <= ram_q;
        end if;
    end process;

end rtl;
