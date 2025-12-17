library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity KeyExpansion is
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        key_exp_en : in  std_logic;
        key_in     : in  std_logic_vector(127 downto 0);
        round_key  : out std_logic_vector(127 downto 0)
    );
end KeyExpansion;

architecture rtl of KeyExpansion is

    subtype word is std_logic_vector(31 downto 0);

    signal W0, W1, W2, W3 : word;
    signal W4, W5, W6, W7 : word;

    signal round_cnt : integer range 0 to 10 := 0;

    -- Rcon table
    type rcon_array is array (1 to 10) of word;
    constant RCON : rcon_array := (
        x"01000000", x"02000000", x"04000000", x"08000000",
        x"10000000", x"20000000", x"40000000", x"80000000",
        x"1B000000", x"36000000"
    );

    -- RotWord register
    signal rot_w3 : word;

    -- S-Box RAM signals
    signal sbox_addr_a, sbox_addr_b : std_logic_vector(8 downto 0);
    signal sbox_q_a, sbox_q_b       : std_logic_vector(7 downto 0);

    signal subword_reg : word;

    ----------------------------------------------------------------
    -- RAM S-BOX COMPONENT
    ----------------------------------------------------------------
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

    ----------------------------------------------------------------
    -- S-BOX INSTANCE (READ-ONLY)
    ----------------------------------------------------------------
    SBOX_RAM : RAM
        port map (
            clock     => clk,
            address_a => sbox_addr_a,
            address_b => sbox_addr_b,
            data_a    => (others => '0'),
            data_b    => (others => '0'),
            wren_a    => '0',
            wren_b    => '0',
            q_a       => sbox_q_a,
            q_b       => sbox_q_b
        );

    ----------------------------------------------------------------
    -- KEY EXPANSION PIPELINE
    ----------------------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                round_cnt <= 0;
                W0 <= (others => '0');
                W1 <= (others => '0');
                W2 <= (others => '0');
                W3 <= (others => '0');

            elsif key_exp_en = '1' then

                -- Load initial key
                if round_cnt = 0 then
                    W0 <= key_in(127 downto 96);
                    W1 <= key_in(95 downto 64);
                    W2 <= key_in(63 downto 32);
                    W3 <= key_in(31 downto 0);
                    round_cnt <= 1;

                else
                    -- Stage 1: RotWord
                    rot_w3 <= W3(23 downto 0) & W3(31 downto 24);

                    -- Stage 2: Feed S-Box (2 bytes)
                    sbox_addr_a <= '0' & rot_w3(31 downto 24);
                    sbox_addr_b <= '0' & rot_w3(23 downto 16);

                    -- Stage 3: Capture first 2 substituted bytes
                    subword_reg(31 downto 24) <= sbox_q_a;
                    subword_reg(23 downto 16) <= sbox_q_b;

                    -- Stage 4: Next 2 bytes
                    sbox_addr_a <= '0' & rot_w3(15 downto 8);
                    sbox_addr_b <= '0' & rot_w3(7 downto 0);

                    subword_reg(15 downto 8) <= sbox_q_a;
                    subword_reg(7 downto 0)  <= sbox_q_b;

                    -- Key schedule XOR chain
                    W4 <= W0 xor subword_reg xor RCON(round_cnt);
                    W5 <= W1 xor W4;
                    W6 <= W2 xor W5;
                    W7 <= W3 xor W6;

                    -- Shift for next round
                    W0 <= W4;
                    W1 <= W5;
                    W2 <= W6;
                    W3 <= W7;

                    if round_cnt < 10 then
                        round_cnt <= round_cnt + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;

    ----------------------------------------------------------------
    -- OUTPUT ROUND KEY
    ----------------------------------------------------------------
    round_key <= W0 & W1 & W2 & W3;

end rtl;
