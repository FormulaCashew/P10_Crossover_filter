library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity IIR is
    port (
        CLK : in std_logic;
        RST : in std_logic;
        STR : in std_logic;
        XIN : in std_logic_vector(15 downto 0);
        YOUT : out std_logic_vector(47 downto 0)
    );
end IIR;

architecture Behavioral of IIR is
    component LoadRegister is
        generic (
            buswidth : integer := 8
            );	
        port (			 
            CLK : in std_logic;
            RST : in std_logic;
            DIN : in std_logic_vector(buswidth-1 downto 0);
            LDR : in std_logic;
            DOUT : out std_logic_vector(buswidth-1 downto 0)
            );
    end component;

    constant a0 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000";
    constant a1 : std_logic_vector(31 downto 0) := "00000000000000100000000000000000";
    constant a2 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000";

    constant b0 : std_logic_vector(31 downto 0) := "11111111111111100001011010111100";
    constant b1 : std_logic_vector(31 downto 0) := "00000000000000001110101000111100";

    constant OUT_GAIN : std_logic_vector(31 downto 0) := "00000000000000000000000000111110";

    signal XXIN : std_logic_vector(31 downto 0);
    signal SUM_IN : std_logic_vector(31 downto 0);
    signal SUM_RET : std_logic_vector(31 downto 0);

    signal MULT_b0 : std_logic_vector(47 downto 0);
    signal MULT_b1 : std_logic_vector(47 downto 0);

    signal DEL_1 : std_logic_vector(15 downto 0);
    signal DEL_2 : std_logic_vector(15 downto 0);

    signal MULT_a0 : std_logic_vector(63 downto 0);
    signal MULT_a1 : std_logic_vector(47 downto 0);
    signal MULT_a2 : std_logic_vector(47 downto 0);

    signal SUM_OUT : std_logic_vector(31 downto 0); --F16.16
    signal SUM_FF : std_logic_vector(31 downto 0);

    signal MULT_OUT : std_logic_vector(63 downto 0); --F32.16 * F16.16 = F48.32


begin
    --BIQUAD TRANSPOSED

    XXIN <= XIN & X"0000"; --convert to F16.16

    MAIN_PROC : process(STR,RST)
    begin
        if RST = '0' then

            SUM_IN <= (others => '0');
            SUM_RET <= (others => '0');
            DEL_1 <= (others => '0');
            DEL_2 <= (others => '0');
            SUM_OUT <= (others => '0');
            SUM_FF <= (others => '0');

        elsif STR = '1' then
            --store values
            DEL_1 <= SUM_IN(31 downto 16);
            DEL_2 <= DEL_1;

            SUM_IN <= std_logic_vector(signed(XXIN) + signed(SUM_RET)); -- F16.16 + F16.16 = F16.16
            SUM_RET <= std_logic_vector(signed(MULT_b0(31 downto 0)) + signed(MULT_b1(31 downto 0))); -- F16.16 + F16.16 = F16.16

            SUM_OUT <= std_logic_vector(signed(MULT_a0(47 downto 16)) + signed(SUM_FF)); -- F16.16 F16.16 = F16.16
            SUM_FF <= std_logic_vector(signed(MULT_a1(31 downto 0)) + signed(MULT_a2(31 downto 0))); -- F16.16 + F16.16 = F16.16

        end if;
    end process;

    MULT_b0 <= std_logic_vector(signed(DEL_1)*signed(b0));    -- F16.0 * F16.16 = F32.16
    MULT_b1 <= std_logic_vector(signed(DEL_2)*signed(b1));    -- F16.0 * F16.16 = F32.16

    MULT_a0 <= std_logic_vector(signed(SUM_IN)*signed(a0));   -- F16.16 * F16.16 = F32.32 -64
    MULT_a1 <= std_logic_vector(signed(DEL_1)*signed(a1));    -- F16.0 * F16.16 = F32.16 -48
    MULT_a2 <= std_logic_vector(signed(DEL_2)*signed(a2));    -- F16.0 * F16.16 = F32.16

    MULT_OUT <= std_logic_vector(signed(OUT_GAIN) * signed(SUM_OUT)); -- F16.16 * F16.16 = F32.32

    YOUT <= MULT_OUT(63 downto 16); -- to F 32.16
end architecture;