library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity AES_Main is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        start        : in  std_logic;
        plaintext    : in  std_logic_vector(127 downto 0);
        -- Input for all 11 round keys
        key_0        : in  std_logic_vector(127 downto 0);
        key_1        : in  std_logic_vector(127 downto 0);
        key_2        : in  std_logic_vector(127 downto 0);
        key_3        : in  std_logic_vector(127 downto 0);
        key_4        : in  std_logic_vector(127 downto 0);
        key_5        : in  std_logic_vector(127 downto 0);
        key_6        : in  std_logic_vector(127 downto 0);
        key_7        : in  std_logic_vector(127 downto 0);
        key_8        : in  std_logic_vector(127 downto 0);
        key_9        : in  std_logic_vector(127 downto 0);
        key_10       : in  std_logic_vector(127 downto 0);
        ciphertext   : out std_logic_vector(127 downto 0);
        busy         : out std_logic;
        done         : out std_logic
    );
end AES_Main;

architecture Behavioral of AES_Main is
    
    -- State machine signals
    signal sm_busy      : std_logic;
    signal sm_round_en  : std_logic;
    signal sm_round_id  : integer range 0 to 10;
    signal sm_state_out : std_logic_vector(3 downto 0);
    
    -- Internal state register
    signal current_state : std_logic_vector(127 downto 0);
    signal next_state    : std_logic_vector(127 downto 0);
    
    -- Round keys storage
    type round_keys_type is array (0 to 10) of std_logic_vector(127 downto 0);
    signal round_keys : round_keys_type;
    signal current_round_key : std_logic_vector(127 downto 0);
    
    -- Component outputs
    signal ark_out       : std_logic_vector(127 downto 0);
    signal subbytes_out  : std_logic_vector(127 downto 0);
    signal shiftrow_out  : std_logic_vector(127 downto 0);
    signal mixcol_out    : std_logic_vector(127 downto 0);
    
    -- SubBytes control
    signal sbox_invsbox  : std_logic := '0';  -- Always 0 for encryption
    
    -- Intermediate signals for SubBytes (processing 2 bytes at a time)
    signal subbytes_stage : integer range 0 to 7 := 0;
    signal subbytes_temp  : std_logic_vector(127 downto 0);
    
    -- Double_SubByte signals
    signal byte_in_a, byte_in_b   : std_logic_vector(7 downto 0);
    signal byte_out_a, byte_out_b : std_logic_vector(7 downto 0);
    
    -- MixColumns signals (4 columns)
    signal mc_e0_0, mc_e1_0, mc_e2_0, mc_e3_0 : std_logic_vector(7 downto 0);
    signal mc_s0_0, mc_s1_0, mc_s2_0, mc_s3_0 : std_logic_vector(7 downto 0);
    signal mc_e0_1, mc_e1_1, mc_e2_1, mc_e3_1 : std_logic_vector(7 downto 0);
    signal mc_s0_1, mc_s1_1, mc_s2_1, mc_s3_1 : std_logic_vector(7 downto 0);
    signal mc_e0_2, mc_e1_2, mc_e2_2, mc_e3_2 : std_logic_vector(7 downto 0);
    signal mc_s0_2, mc_s1_2, mc_s2_2, mc_s3_2 : std_logic_vector(7 downto 0);
    signal mc_e0_3, mc_e1_3, mc_e2_3, mc_e3_3 : std_logic_vector(7 downto 0);
    signal mc_s0_3, mc_s1_3, mc_s2_3, mc_s3_3 : std_logic_vector(7 downto 0);
    
    -- Done flag
    signal done_flag : std_logic := '0';
    
    -- Component declarations
    component AES_State_Machine is
        port (
            clk      : in  std_logic;
            reset    : in  std_logic;
            start    : in  std_logic;
            busy     : out std_logic;
            round_en : out std_logic;
            round_id : out integer range 0 to 10;
            state_out: out std_logic_vector(3 downto 0)
        );
    end component;
    
    component AddRoundKey is
        port (
            KeyRound       : in  STD_LOGIC_VECTOR(127 downto 0);
            IN_AddRoundKey : in  STD_LOGIC_VECTOR(127 downto 0);
            OUT_AddRoundKey: out STD_LOGIC_VECTOR(127 downto 0)
        );
    end component;
    
    component Double_SubByte is
        port (
            clk            : in  std_logic;
            Sbox_InvSbox   : in  std_logic;
            byte_in_a      : in  std_logic_vector(7 downto 0);
            byte_in_b      : in  std_logic_vector(7 downto 0);
            byte_out_a     : out std_logic_vector(7 downto 0);
            byte_out_b     : out std_logic_vector(7 downto 0)
        );
    end component;
    
    component ShiftRow is
        port (
            clk       : in  std_logic;
            IN_State  : in  std_logic_vector(127 downto 0);
            OUT_State : out std_logic_vector(127 downto 0)
        );
    end component;
    
    component MixColumns is
        Port (
            E0, E1, E2, E3 : in  std_logic_vector(7 downto 0);
            S0, S1, S2, S3 : out std_logic_vector(7 downto 0)
        );
    end component;

begin

    -- Instantiate State Machine
    state_machine_inst : AES_State_Machine
        port map (
            clk       => clk,
            reset     => reset,
            start     => start,
            busy      => sm_busy,
            round_en  => sm_round_en,
            round_id  => sm_round_id,
            state_out => sm_state_out
        );
    
    -- Instantiate AddRoundKey
    add_round_key_inst : AddRoundKey
        port map (
            KeyRound        => current_round_key,
            IN_AddRoundKey  => current_state,
            OUT_AddRoundKey => ark_out
        );
    
    -- Instantiate Double_SubByte
    double_subbyte_inst : Double_SubByte
        port map (
            clk          => clk,
            Sbox_InvSbox => sbox_invsbox,
            byte_in_a    => byte_in_a,
            byte_in_b    => byte_in_b,
            byte_out_a   => byte_out_a,
            byte_out_b   => byte_out_b
        );
    
    -- Instantiate ShiftRow
    shiftrow_inst : ShiftRow
        port map (
            clk       => clk,
            IN_State  => current_state,
            OUT_State => shiftrow_out
        );
    
    -- Instantiate 4 MixColumns (one for each column)
    mixcol_0 : MixColumns
        port map (
            E0 => mc_e0_0, E1 => mc_e1_0, E2 => mc_e2_0, E3 => mc_e3_0,
            S0 => mc_s0_0, S1 => mc_s1_0, S2 => mc_s2_0, S3 => mc_s3_0
        );
    
    mixcol_1 : MixColumns
        port map (
            E0 => mc_e0_1, E1 => mc_e1_1, E2 => mc_e2_1, E3 => mc_e3_1,
            S0 => mc_s0_1, S1 => mc_s1_1, S2 => mc_s2_1, S3 => mc_s3_1
        );
    
    mixcol_2 : MixColumns
        port map (
            E0 => mc_e0_2, E1 => mc_e1_2, E2 => mc_e2_2, E3 => mc_e3_2,
            S0 => mc_s0_2, S1 => mc_s1_2, S2 => mc_s2_2, S3 => mc_s3_2
        );
    
    mixcol_3 : MixColumns
        port map (
            E0 => mc_e0_3, E1 => mc_e1_3, E2 => mc_e2_3, E3 => mc_e3_3,
            S0 => mc_s0_3, S1 => mc_s1_3, S2 => mc_s2_3, S3 => mc_s3_3
        );
    
    -- Load round keys from input ports
    process(clk, reset)
    begin
        if reset = '1' then
            round_keys(0) <= (others => '0');
            round_keys(1) <= (others => '0');
            round_keys(2) <= (others => '0');
            round_keys(3) <= (others => '0');
            round_keys(4) <= (others => '0');
            round_keys(5) <= (others => '0');
            round_keys(6) <= (others => '0');
            round_keys(7) <= (others => '0');
            round_keys(8) <= (others => '0');
            round_keys(9) <= (others => '0');
            round_keys(10) <= (others => '0');
        elsif rising_edge(clk) then
            -- Load keys from inputs
            round_keys(0) <= key_0;
            round_keys(1) <= key_1;
            round_keys(2) <= key_2;
            round_keys(3) <= key_3;
            round_keys(4) <= key_4;
            round_keys(5) <= key_5;
            round_keys(6) <= key_6;
            round_keys(7) <= key_7;
            round_keys(8) <= key_8;
            round_keys(9) <= key_9;
            round_keys(10) <= key_10;
        end if;
    end process;
    
    -- Round key multiplexer
    process(sm_round_id, round_keys)
    begin
        case sm_round_id is
            when 0 => current_round_key <= round_keys(0);
            when 1 => current_round_key <= round_keys(1);
            when 2 => current_round_key <= round_keys(2);
            when 3 => current_round_key <= round_keys(3);
            when 4 => current_round_key <= round_keys(4);
            when 5 => current_round_key <= round_keys(5);
            when 6 => current_round_key <= round_keys(6);
            when 7 => current_round_key <= round_keys(7);
            when 8 => current_round_key <= round_keys(8);
            when 9 => current_round_key <= round_keys(9);
            when 10 => current_round_key <= round_keys(10);
            when others => current_round_key <= round_keys(0);
        end case;
    end process;
    
    -- Main datapath process
    process(clk, reset)
    begin
        if reset = '1' then
            current_state <= (others => '0');
            subbytes_stage <= 0;
            done_flag <= '0';
            
        elsif rising_edge(clk) then
            
            -- State machine control
            case sm_state_out is
                
                when "0000" =>  -- IDLE
                    if start = '1' then
                        current_state <= plaintext;
                        done_flag <= '0';
                    end if;
                
                when "0001" =>  -- ARK_INIT
                    current_state <= ark_out;
                
                when "0010" =>  -- ROUNDS_MAIN_SUBBYTES
                    -- Process SubBytes 2 bytes at a time over 8 cycles
                    if subbytes_stage = 0 then
                        subbytes_temp <= current_state;
                    end if;
                    
                    -- Update processed bytes
                    if subbytes_stage > 0 and subbytes_stage <= 8 then
                        subbytes_temp(127 - (subbytes_stage-1)*16 downto 120 - (subbytes_stage-1)*16) <= byte_out_a;
                        subbytes_temp(119 - (subbytes_stage-1)*16 downto 112 - (subbytes_stage-1)*16) <= byte_out_b;
                    end if;
                    
                    if subbytes_stage < 8 then
                        subbytes_stage <= subbytes_stage + 1;
                    else
                        current_state <= subbytes_temp;
                        subbytes_stage <= 0;
                    end if;
                
                when "0011" =>  -- ROUNDS_MAIN_SHIFTROW
                    current_state <= shiftrow_out;
                
                when "0100" =>  -- ROUNDS_MAIN_MIXCOLS
                    current_state <= mixcol_out;
                
                when "0101" =>  -- ROUNDS_MAIN_ADDROUND
                    current_state <= ark_out;
                
                when "0110" =>  -- ROUND_FINAL_SUBBYTES
                    -- Process SubBytes for final round
                    if subbytes_stage = 0 then
                        subbytes_temp <= current_state;
                    end if;
                    
                    if subbytes_stage > 0 and subbytes_stage <= 8 then
                        subbytes_temp(127 - (subbytes_stage-1)*16 downto 120 - (subbytes_stage-1)*16) <= byte_out_a;
                        subbytes_temp(119 - (subbytes_stage-1)*16 downto 112 - (subbytes_stage-1)*16) <= byte_out_b;
                    end if;
                    
                    if subbytes_stage < 8 then
                        subbytes_stage <= subbytes_stage + 1;
                    else
                        current_state <= subbytes_temp;
                        subbytes_stage <= 0;
                    end if;
                
                when "0111" =>  -- ROUND_FINAL_SHIFTROW
                    current_state <= shiftrow_out;
                
                when "1000" =>  -- ROUND_FINAL_ADDROUND
                    current_state <= ark_out;
                
                when "1001" =>  -- DONE
                    done_flag <= '1';
                
                when others =>
                    null;
            end case;
        end if;
    end process;
    
    -- SubBytes byte selection
    byte_in_a <= current_state(127 - subbytes_stage*16 downto 120 - subbytes_stage*16) 
                 when subbytes_stage < 8 else (others => '0');
    byte_in_b <= current_state(119 - subbytes_stage*16 downto 112 - subbytes_stage*16) 
                 when subbytes_stage < 8 else (others => '0');
    
    -- MixColumns input mapping (column-wise)
    mc_e0_0 <= shiftrow_out(127 downto 120);
    mc_e1_0 <= shiftrow_out(119 downto 112);
    mc_e2_0 <= shiftrow_out(111 downto 104);
    mc_e3_0 <= shiftrow_out(103 downto 96);
    
    mc_e0_1 <= shiftrow_out(95 downto 88);
    mc_e1_1 <= shiftrow_out(87 downto 80);
    mc_e2_1 <= shiftrow_out(79 downto 72);
    mc_e3_1 <= shiftrow_out(71 downto 64);
    
    mc_e0_2 <= shiftrow_out(63 downto 56);
    mc_e1_2 <= shiftrow_out(55 downto 48);
    mc_e2_2 <= shiftrow_out(47 downto 40);
    mc_e3_2 <= shiftrow_out(39 downto 32);
    
    mc_e0_3 <= shiftrow_out(31 downto 24);
    mc_e1_3 <= shiftrow_out(23 downto 16);
    mc_e2_3 <= shiftrow_out(15 downto 8);
    mc_e3_3 <= shiftrow_out(7 downto 0);
    
    -- MixColumns output assembly
    mixcol_out <= mc_s0_0 & mc_s1_0 & mc_s2_0 & mc_s3_0 &
                  mc_s0_1 & mc_s1_1 & mc_s2_1 & mc_s3_1 &
                  mc_s0_2 & mc_s1_2 & mc_s2_2 & mc_s3_2 &
                  mc_s0_3 & mc_s1_3 & mc_s2_3 & mc_s3_3;
    
    -- Output assignments
    ciphertext <= current_state;
    busy <= sm_busy;
    done <= done_flag;

end Behavioral;