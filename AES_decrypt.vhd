library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.AES_Package.ALL; 

entity AES_Decryption_Top is
    Port ( 
        clk           : in  STD_LOGIC;
        reset         : in  STD_LOGIC;
        start         : in  STD_LOGIC;
        
   
        ciphertext    : in  STD_LOGIC_VECTOR(127 downto 0);
        
    
        round_key_in  : in  STD_LOGIC_VECTOR(127 downto 0);
        round_sel     : out INTEGER range 0 to 10;
        
  
        plaintext     : out STD_LOGIC_VECTOR(127 downto 0);
        done          : out STD_LOGIC
    );
end AES_Decryption_Top;

architecture Behavioral of AES_Decryption_Top is


    component AddRoundKey is
        port (
            KeyRound        : in  STD_LOGIC_VECTOR(127 downto 0);
            IN_AddRoundKey  : in  STD_LOGIC_VECTOR(127 downto 0);
            OUT_AddRoundKey : out STD_LOGIC_VECTOR(127 downto 0)
        );
    end component;

    component InvSubByte_RAM is
        port (
            clk      : in  std_logic;
            byte_in  : in  std_logic_vector(7 downto 0);
            byte_out : out std_logic_vector(7 downto 0)
        );
    end component;

    component InvShiftRows is
        Port (
            state_in  : in  State_Array;
            state_out : out State_Array
        );
    end component;

    component InvMixColumn is
        Port (
            data_in  : in  STD_LOGIC_VECTOR (127 downto 0);
            data_out : out STD_LOGIC_VECTOR (127 downto 0)
        );
    end component;


    type state_machine_type is (IDLE, PRE_ROUND, ROUND_LOOP_SHIFT_SUB, ROUND_LOOP_MIX, FINAL_ROUND, FINISHED);
    signal current_state : state_machine_type;
    signal round_counter : integer range 0 to 10;

    -- Data Path Signals
    signal state_reg         : std_logic_vector(127 downto 0); -- The main 128-bit register
    signal next_state_logic  : std_logic_vector(127 downto 0);
    
    -- Intermediate Interconnects
    signal ark_out           : std_logic_vector(127 downto 0);
    signal isr_in_matrix     : State_Array;
    signal isr_out_matrix    : State_Array;
    signal isr_out_flat      : std_logic_vector(127 downto 0);
    signal isb_out_flat      : std_logic_vector(127 downto 0);
    signal imc_out           : std_logic_vector(127 downto 0);

    -- Internal wires for S-Box Parallelism
    type byte_array_16 is array (0 to 15) of std_logic_vector(7 downto 0);
    signal sbox_in_array     : byte_array_16;
    signal sbox_out_array    : byte_array_16;

begin


    process(state_reg)
    begin
        for i in 0 to 3 loop
            for j in 0 to 3 loop
               
                isr_in_matrix(i,j) <= state_reg(127 - (i*32 + j*8) downto 120 - (i*32 + j*8)); 
            end loop;
        end loop;
    end process;

    process(isr_out_matrix)
    begin
        for i in 0 to 3 loop
            for j in 0 to 3 loop
                isr_out_flat(127 - (i*32 + j*8) downto 120 - (i*32 + j*8)) <= isr_out_matrix(i,j);
            end loop;
        end loop;
    end process;
    

    process(sbox_out_array)
    begin
        for k in 0 to 15 loop
            isb_out_flat(127 - (k*8) downto 120 - (k*8)) <= sbox_out_array(k);
        end loop;
    end process;


    INST_INV_SHIFT_ROWS: InvShiftRows
    port map (
        state_in  => isr_in_matrix,
        state_out => isr_out_matrix
    );


    GEN_SBOX: for k in 0 to 15 generate
        -- Connect input bytes from ShiftRows output
        sbox_in_array(k) <= isr_out_flat(127 - (k*8) downto 120 - (k*8));
        
        U_SBOX: InvSubByte_RAM
        port map (
            clk      => clk,
            byte_in  => sbox_in_array(k), 
            byte_out => sbox_out_array(k) -- Result available on next clock
        );
    end generate GEN_SBOX;

   
    INST_ADD_ROUND_KEY: AddRoundKey
    port map (
        KeyRound        => round_key_in,
        IN_AddRoundKey  => isb_out_flat, -- Usually comes after SubBytes
        OUT_AddRoundKey => ark_out
    );

  
    INST_INV_MIX_COLUMNS: InvMixColumn
    port map (
        data_in  => ark_out, -- Input comes from AddRoundKey
        data_out => imc_out
    );

   
    round_sel <= round_counter;

    process(clk, reset)
    begin
        if reset = '1' then
            current_state <= IDLE;
            round_counter <= 10;
            state_reg <= (others => '0');
            done <= '0';
            plaintext <= (others => '0');
            
        elsif rising_edge(clk) then
            case current_state is
                
                when IDLE =>
                    done <= '0';
                    round_counter <= 10; 
                    if start = '1' then
                        
                        state_reg <= ciphertext xor round_key_in;
                        current_state <= PRE_ROUND;
                    end if;

                when PRE_ROUND =>
                    
                    round_counter <= 9;
                    current_state <= ROUND_LOOP_SHIFT_SUB;

                when ROUND_LOOP_SHIFT_SUB =>
                    
                    current_state <= ROUND_LOOP_MIX;

                when ROUND_LOOP_MIX =>
                    
                    
                    if round_counter > 0 then
                       
                        state_reg <= imc_out;
                        round_counter <= round_counter - 1;
                        
                        if (round_counter - 1) = 0 then
                             current_state <= FINAL_ROUND;
                        else
                             current_state <= ROUND_LOOP_SHIFT_SUB;
                        end if;
                    else
                        
                        current_state <= FINAL_ROUND;
                    end if;

                when FINAL_ROUND =>
                    
                    state_reg <= ark_out; -- Capture result of (SubBytes XOR Key0)
                    plaintext <= ark_out; -- Output final result
                    done <= '1';
                    current_state <= FINISHED;

                when FINISHED =>
                    if start = '0' then
                        current_state <= IDLE;
                    end if;
                    
            end case;
        end if;
    end process;
    
   
    process(clk, reset)
    begin
        if reset = '1' then
            current_state <= IDLE;
            round_counter <= 10;
            state_reg <= (others => '0');
            done <= '0';
        elsif rising_edge(clk) then
            case current_state is
                when IDLE =>
                    done <= '0';
                    round_counter <= 10; 
                    if start = '1' then
                        state_reg <= ciphertext xor round_key_in; -- Initial Key (Round 10)
                        round_counter <= 9;
                        current_state <= ROUND_LOOP_SHIFT_SUB;
                    end if;

                when ROUND_LOOP_SHIFT_SUB =>
                 
                    current_state <= ROUND_LOOP_MIX;

                when ROUND_LOOP_MIX =>
                    
                    if round_counter > 0 then
                  
                        state_reg <= imc_out;
                        round_counter <= round_counter - 1;
                        current_state <= ROUND_LOOP_SHIFT_SUB; -- Loop back
                    else
                       
                        state_reg <= ark_out;
                        plaintext <= ark_out;
                        done <= '1';
                        current_state <= FINISHED;
                    end if;

                when FINISHED =>
                    if start = '0' then
                        current_state <= IDLE;
                    end if;
                    
                when others =>
                    current_state <= IDLE;
            end case;
        end if;
    end process;

end Behavioral;