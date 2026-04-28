library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Crossover is
    port (
        CLK : in std_logic;
        RST : in std_logic;
        STR_LP : in std_logic;
        STR_BP : in std_logic;
        STR_HP : in std_logic;
        XIN : in std_logic_vector(15 downto 0);
        LP : out std_logic_vector(15 downto 0);
        BP : out std_logic_vector(15 downto 0);
        HP : out std_logic_vector(15 downto 0)
    );
end Crossover;

architecture Structural of Crossover is
    component IIR_2 is
        generic(
            a0 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000";
            a1 : std_logic_vector(31 downto 0) := "00000000000000100000000000000000"; --F16.16
            a2 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000"; --F16.16
            GAIN : std_logic_vector(15 downto 0) := "0000000000111110"; --F0.16
            b0 : std_logic_vector(31 downto 0) := "11111111111111100001011010111100"; --F16.16
            b1 : std_logic_vector(31 downto 0) := "00000000000000001110101000111100" --F16.16
        );
        port (
            CLK : in std_logic;
            RST : in std_logic;
            STR : in std_logic;
            XIN : in std_logic_vector(15 downto 0);
            YOUT : out std_logic_vector(15 downto 0)
        );
    end component;

    component IIR_21 is
        generic(
            a0 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000";
            a1 : std_logic_vector(31 downto 0) := "00000000000000100000000000000000"; --F16.16
            a2 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000"; --F16.16
            GAIN : std_logic_vector(31 downto 0) := "00000000000000000000000000111110"; --F16.16
            b0 : std_logic_vector(31 downto 0) := "11111111111111100001011010111100"; --F16.16
            b1 : std_logic_vector(31 downto 0) := "00000000000000001110101000111100" --F16.16
        );
        port (
            CLK : in std_logic;
            RST : in std_logic;
            STR : in std_logic;
            XIN : in std_logic_vector(15 downto 0);
            YOUT : out std_logic_vector(15 downto 0)
        );
    end component;

    signal BP_seg1 : std_logic_vector(15 downto 0):=(others => '0');
    signal LP_seg1 : std_logic_vector(15 downto 0):=(others => '0');
    signal BP_seg2 : std_logic_vector(15 downto 0):=(others => '0');

begin
    --2xLP is working
    U_LP1 : IIR_21
    generic map(
        a0 => "00000000000000010000000000000000",
        a1 => "00000000000000100000000000000000",
        a2 => "00000000000000010000000000000000",
        GAIN => "00000000000000000000000000111111",
        b0 => "11111111111111100000110100000000",
        b1 => "00000000000000001111001111111100"
    )
    port map(CLK => CLK,RST => RST,STR => STR_LP,XIN => XIN,YOUT => LP_seg1);
    U_LP2 : IIR_21
    generic map(
        a0 => "00000000000000010000000000000000",
        a1 => "00000000000000100000000000000000",
        a2 => "00000000000000010000000000000000",
        GAIN => "00000000000000000000000000111101",
        b0 => "11111111111111100001110100000111",
        b1 => "00000000000000001110001111101101"
    )
    port map(CLK => CLK,RST => RST,STR => STR_LP,XIN => LP_seg1,YOUT => LP);

    --LP (U_BP1) is working
    U_BP1 : IIR_21
    generic map(
        a0 => "00000000000000010000000000000000",
        a1 => "00000000000000100000000000000000",
        a2 => "00000000000000010000000000000000",
        GAIN => "00000000000000000000101010010000",
        b0 => "11111111111111100111101101010101",
        b1 => "00000000000000001011010000110111"
    )
    port map(CLK => CLK,RST => RST,STR => STR_BP,XIN => XIN,YOUT => BP_seg1);

    --LP_2 (U_BP2) is working
    U_BP2 : IIR_21
    generic map(
        a0 => "00000000000000010000000000000000",
        a1 => "00000000000000100000000000000000",
        a2 => "00000000000000010000000000000000",--0000000000000000
        GAIN => "00000000000000000000100111010100",
        b0 => "11111111111111101011111010011011",
        b1 => "00000000000000000110100010110101"
    )
    port map(CLK => CLK,RST => RST,STR => STR_BP,XIN => BP_seg1,YOUT => BP_seg2);

    U_BP3 : IIR_2 --used from working ver
    generic map(
        a0 => "00000000000100000000000000000000",
        a1 => "11111111111000000000000000000000",
        a2 => "00000000000100000000000000000000",
        GAIN => "0000111001100110",
        b0 => "11111111111111100001011010111100",
        b1 => "00000000000000001110101000111100"
    )
    port map(CLK => CLK,RST => RST,STR => STR_BP,XIN => BP_seg2,YOUT => BP);

    --Working
    U_HP : IIR_2
    generic map(
        a0 => "00000000000001110000000000000000",
        a1 => "11111111111100100000000000000000",
        a2 => "00000000000001110000000000000000",
        GAIN => "1110010001011111",
        b0 => "11111111111111100011110001001110",
        b1 => "00000000000000001100110111001011"
    )
    port map(CLK => CLK,RST => RST,STR => STR_HP,XIN => XIN,YOUT => HP);
end architecture;