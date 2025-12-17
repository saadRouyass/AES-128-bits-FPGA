library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity AES_Main_TB is
end AES_Main_TB;

architecture Behavioral of AES_Main_TB is

    -- Component Declaration
    component AES_Main is
        port (
            clk          : in  std_logic;
            reset        : in  std_logic;
            start        : in  std_logic;
            plaintext    : in  std_logic_vector(127 downto 0);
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
    end component;

    -- Test signals
    signal clk          : std_logic := '0';
    signal reset        : std_logic := '0';
    signal start        : std_logic := '0';
    signal plaintext    : std_logic_vector(127 downto 0);
    signal key_0        : std_logic_vector(127 downto 0);
    signal key_1        : std_logic_vector(127 downto 0);
    signal key_2        : std_logic_vector(127 downto 0);
    signal key_3        : std_logic_vector(127 downto 0);
    signal key_4        : std_logic_vector(127 downto 0);
    signal key_5        : std_logic_vector(127 downto 0);
    signal key_6        : std_logic_vector(127 downto 0);
    signal key_7        : std_logic_vector(127 downto 0);
    signal key_8        : std_logic_vector(127 downto 0);
    signal key_9        : std_logic_vector(127 downto 0);
    signal key_10       : std_logic_vector(127 downto 0);
    signal ciphertext   : std_logic_vector(127 downto 0);
    signal busy         : std_logic;
    signal done         : std_logic;
    
    -- Clock period
    constant clk_period : time := 10 ns;
    
    -- Simulation control
    signal sim_done : boolean := false;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: AES_Main
        port map (
            clk        => clk,
            reset      => reset,
            start      => start,
            plaintext  => plaintext,
            key_0      => key_0,
            key_1      => key_1,
            key_2      => key_2,
            key_3      => key_3,
            key_4      => key_4,
            key_5      => key_5,
            key_6      => key_6,
            key_7      => key_7,
            key_8      => key_8,
            key_9      => key_9,
            key_10     => key_10,
            ciphertext => ciphertext,
            busy       => busy,
            done       => done
        );

    -- Clock generation process
    clk_process: process
    begin
        while not sim_done loop
            clk <= '0';
            wait for clk_period/2;
            clk <= '1';
            wait for clk_period/2;
        end loop;
        wait;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- Initialize
        reset <= '1';
        start <= '0';
        wait for clk_period * 2;
        
        reset <= '0';
        wait for clk_period * 2;
        
        -- Test Case 1: NIST FIPS 197 Example
        -- Plaintext: 00112233445566778899aabbccddeeff
        -- Cipher Key: 000102030405060708090a0b0c0d0e0f
        -- Expected Ciphertext: 69c4e0d86a7b0430d8cdb78070b4c55a
        
        plaintext <= x"00112233445566778899aabbccddeeff";
        
        -- Round keys generated from NIST example
        key_0  <= x"000102030405060708090a0b0c0d0e0f";
        key_1  <= x"d6aa74fdd2af72fadaa678f1d6ab76fe";
        key_2  <= x"b692cf0b643dbdf1be9bc5006830b3fe";
        key_3  <= x"b6ff744ed2c2c9bf6c590cbf0469bf41";
        key_4  <= x"47f7f7bc95353e03f96c32bcfd058dfd";
        key_5  <= x"3caaa3e8a99f9deb50f3af57adf622aa";
        key_6  <= x"5e390f7df7a69296a7553dc10aa31f6b";
        key_7  <= x"14f9701ae35fe28c440adf4d4ea9c026";
        key_8  <= x"47438735a41c65b9e016baf4aebf7ad2";
        key_9  <= x"549932d1f08557681093ed9cbe2c974e";
        key_10 <= x"13111d7fe3944a17f307a78b4d2b30c5";
        
        wait for clk_period * 2;
        
        start <= '1';
        wait for clk_period;
        start <= '0';
        
        wait until done = '1';
        wait for clk_period * 5;
        
        -- Test Case 2: NIST Test Vector 2
        -- Plaintext: 6bc1bee22e409f96e93d7e117393172a
        -- Cipher Key: 2b7e151628aed2a6abf7158809cf4f3c
        -- Expected Ciphertext: 3ad77bb40d7a3660a89ecaf32466ef97
        
        reset <= '1';
        wait for clk_period * 2;
        reset <= '0';
        wait for clk_period * 2;
        
        plaintext <= x"6bc1bee22e409f96e93d7e117393172a";
        
        -- Round keys for second test
        key_0  <= x"2b7e151628aed2a6abf7158809cf4f3c";
        key_1  <= x"a0fafe1788542cb123a339392a6c7605";
        key_2  <= x"f2c295f27a96b9435935807a7359f67f";
        key_3  <= x"3d80477d4716fe3e1e237e446d7a883b";
        key_4  <= x"ef44a541a8525b7fb671253bdb0bad00";
        key_5  <= x"d4d1c6f87c839d87caf2b8bc11f915bc";
        key_6  <= x"6d88a37a110b3efddbf98641ca0093fd";
        key_7  <= x"4e54f70e5f5fc9f384a64fb24ea6dc4f";
        key_8  <= x"ead27321b58dbad2312bf5607f8d292f";
        key_9  <= x"ac7766f319fadc2128d12941575c006e";
        key_10 <= x"d014f9a8c9ee2589e13f0cc8b6630ca6";
        
        wait for clk_period * 2;
        
        start <= '1';
        wait for clk_period;
        start <= '0';
        
        wait until done = '1';
        wait for clk_period * 5;
        
        -- Test Case 3: All zeros
        reset <= '1';
        wait for clk_period * 2;
        reset <= '0';
        wait for clk_period * 2;
        
        plaintext <= x"00000000000000000000000000000000";
        
        -- Round keys for all zeros
        key_0  <= x"00000000000000000000000000000000";
        key_1  <= x"62636363636363636363636363636363";
        key_2  <= x"9b9898c9f9fbfbaa9b9898c9f9fbfbaa";
        key_3  <= x"90973450696ccffaf2f457330b0fac99";
        key_4  <= x"ee06da7b876a1581759e42b27e91ee2b";
        key_5  <= x"7f2e2b88f8443e098dda7cbbf34b9290";
        key_6  <= x"ec614b851425758c99ff09376ab49ba7";
        key_7  <= x"217517873550620bacaf6b3cc61bf09b";
        key_8  <= x"0ef903333ba9613897060a04511dfa9f";
        key_9  <= x"b1d4d8e28a7db9da1d7bb3de4c664941";
        key_10 <= x"b4ef5bcb3e92e21123e951cf6f8f188e";
        
        wait for clk_period * 2;
        
        start <= '1';
        wait for clk_period;
        start <= '0';
        
        wait until done = '1';
        wait for clk_period * 10;
        
        -- End simulation
        sim_done <= true;
        wait;
        
    end process;
    
    -- Timeout watchdog
    timeout_proc: process
    begin
        wait for 100 us;
        if not sim_done then
            assert false severity failure;
        end if;
        wait;
    end process;

end Behavioral;