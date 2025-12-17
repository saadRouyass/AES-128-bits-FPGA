library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Double_SubByte is
end entity tb_Double_SubByte;

architecture testbench of tb_Double_SubByte is
    -- Component declaration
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
    
    -- Clock period definition
    constant CLK_PERIOD : time := 10 ns;
    
    -- Testbench signals
    signal clk          : std_logic := '0';
    signal Sbox_InvSbox : std_logic := '0';
    signal byte_in_a    : std_logic_vector(7 downto 0) := (others => '0');
    signal byte_in_b    : std_logic_vector(7 downto 0) := (others => '0');
    signal byte_out_a   : std_logic_vector(7 downto 0);
    signal byte_out_b   : std_logic_vector(7 downto 0);
    
    -- Control signal for stopping clock
    signal sim_done     : boolean := false;
    
begin
    -- Instantiate the Unit Under Test (UUT)
    UUT: Double_SubByte
        port map (
            clk          => clk,
            Sbox_InvSbox => Sbox_InvSbox,
            byte_in_a    => byte_in_a,
            byte_in_b    => byte_in_b,
            byte_out_a   => byte_out_a,
            byte_out_b   => byte_out_b
        );
    
    -- Clock generation process
    clk_process: process
    begin
        while not sim_done loop
            clk <= '0';
            wait for CLK_PERIOD/2;
            clk <= '1';
            wait for CLK_PERIOD/2;
        end loop;
        wait;
    end process;
    
    -- Stimulus process
    stim_process: process
    begin
        wait for CLK_PERIOD * 2;
        
        -- Test SBox mode
        Sbox_InvSbox <= '0';
        byte_in_a <= X"00";
        byte_in_b <= X"FF";
        wait for CLK_PERIOD * 3;
        
        byte_in_a <= X"53";
        byte_in_b <= X"A5";
        wait for CLK_PERIOD * 3;
        
        byte_in_a <= X"01";
        byte_in_b <= X"02";
        wait for CLK_PERIOD * 3;
        
        -- Test InvSBox mode
        Sbox_InvSbox <= '1';
        byte_in_a <= X"00";
        byte_in_b <= X"FF";
        wait for CLK_PERIOD * 3;
        
        byte_in_a <= X"63";
        byte_in_b <= X"7C";
        wait for CLK_PERIOD * 3;
        
        -- Test mode switching
        Sbox_InvSbox <= '0';
        byte_in_a <= X"11";
        byte_in_b <= X"22";
        wait for CLK_PERIOD * 3;
        
        Sbox_InvSbox <= '1';
        byte_in_a <= X"33";
        byte_in_b <= X"44";
        wait for CLK_PERIOD * 3;
        
        -- Continuous operation
        Sbox_InvSbox <= '0';
        for i in 0 to 15 loop
            byte_in_a <= std_logic_vector(to_unsigned(i*16, 8));
            byte_in_b <= std_logic_vector(to_unsigned(i*16 + 8, 8));
            wait for CLK_PERIOD;
        end loop;
        
        wait for CLK_PERIOD * 3;
        sim_done <= true;
        wait;
    end process;

end architecture testbench;