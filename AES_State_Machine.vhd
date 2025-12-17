library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity AES_State_Machine is
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        start    : in  std_logic;
        busy     : out std_logic;
        round_en : out std_logic;  -- signal pour activer une opération round
        round_id : out integer range 0 to 10;  -- identifiant du round courant
        state_out: out std_logic_vector(3 downto 0)  -- état actuel (pour debug)
    );
end AES_State_Machine;

architecture Behavioral of AES_State_Machine is

    -- Définition des états
    type fstate_type is (
        IDLE, ARK_INIT,
        ROUNDS_MAIN_SUBBYTES, ROUNDS_MAIN_SHIFTROW,
        ROUNDS_MAIN_MIXCOLS, ROUNDS_MAIN_ADDROUND,
        ROUND_FINAL_SUBBYTES, ROUND_FINAL_SHIFTROW,
        ROUND_FINAL_ADDROUND, DONE
    );

    signal current_state, next_state : fstate_type;
    signal round_counter : integer range 0 to 10 := 0;

begin

    ------------------------------------------------------------------------
    -- Process de transition d'état
    ------------------------------------------------------------------------
    process(clk, reset)
    begin
        if reset = '1' then
            current_state <= IDLE;
            round_counter <= 0;
        elsif rising_edge(clk) then
            current_state <= next_state;
            if current_state = ROUNDS_MAIN_ADDROUND then
                if round_counter < 9 then
                    round_counter <= round_counter + 1;
                end if;
            elsif current_state = IDLE then
                round_counter <= 0;
            end if;
        end if;
    end process;

    ------------------------------------------------------------------------
    -- Logique de la machine à états
    ------------------------------------------------------------------------
    process(current_state, start, round_counter)
    begin
        -- valeurs par défaut
        next_state <= current_state;
        busy <= '1';
        round_en <= '0';

        case current_state is

            when IDLE =>
                busy <= '0';
                if start = '1' then
                    next_state <= ARK_INIT;
                end if;

            when ARK_INIT =>
                round_en <= '1';  -- activer AddRoundKey initial
                next_state <= ROUNDS_MAIN_SUBBYTES;

            when ROUNDS_MAIN_SUBBYTES =>
                round_en <= '1';
                next_state <= ROUNDS_MAIN_SHIFTROW;

            when ROUNDS_MAIN_SHIFTROW =>
                next_state <= ROUNDS_MAIN_MIXCOLS;

            when ROUNDS_MAIN_MIXCOLS =>
                next_state <= ROUNDS_MAIN_ADDROUND;

            when ROUNDS_MAIN_ADDROUND =>
                round_en <= '1';
                if round_counter = 9 then
                    next_state <= ROUND_FINAL_SUBBYTES;
                else
                    next_state <= ROUNDS_MAIN_SUBBYTES;
                end if;

            when ROUND_FINAL_SUBBYTES =>
                next_state <= ROUND_FINAL_SHIFTROW;

            when ROUND_FINAL_SHIFTROW =>
                next_state <= ROUND_FINAL_ADDROUND;

            when ROUND_FINAL_ADDROUND =>
                round_en <= '1';
                next_state <= DONE;

            when DONE =>
                busy <= '0';
                next_state <= IDLE;

            when others =>
                next_state <= IDLE;
        end case;
    end process;

    ------------------------------------------------------------------------
    -- Sorties pour debug et suivi
    ------------------------------------------------------------------------
    round_id  <= round_counter;
    state_out <= std_logic_vector(to_unsigned(fstate_type'pos(current_state), 4));

end Behavioral;
