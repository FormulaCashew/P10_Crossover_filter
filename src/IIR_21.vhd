library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity IIR_21 is
    generic(
        a0 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000";
        a1 : std_logic_vector(31 downto 0) := "00000000000000100000000000000000"; --F16.16
        a2 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000"; --F16.16
        GAIN : std_logic_vector(31 downto 0) := "00000000000000000000000000111110"; --F0.16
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
end IIR_21;

architecture Behavioral of IIR_21 is

    constant bus_in : integer := 17;

    signal DEL_IN_1 : std_logic_vector(bus_in-1 downto 0);
    signal DEL_IN_2 : std_logic_vector(bus_in-1 downto 0);

    signal MULT_a0 : std_logic_vector(48 downto 0); --F32.16
    signal MULT_a1 : std_logic_vector(48 downto 0); --F32.16
    signal MULT_a2 : std_logic_vector(48 downto 0); --F32.16

    signal SUM_IN : std_logic_vector(48 downto 0); --F32.16
    signal SUM_FF : std_logic_vector(48 downto 0); --F32.16

    signal GAIN_OUT : std_logic_vector(47 downto 0);

    -----------------------------------------------------------------------

    signal YAUX : std_logic_vector(15 downto 0); -- F16.0
    signal XAUX : std_logic_vector(31 downto 0);
    signal DEL_OUT_1 : std_logic_vector(15 downto 0);
    signal DEL_OUT_2 : std_logic_vector(15 downto 0);

    signal MULT_b0 : std_logic_vector(47 downto 0);
    signal MULT_b1 : std_logic_vector(47 downto 0);
    signal SUM_OUT : std_logic_vector(47 downto 0);
    -----------------------------------------------------------------------


begin
    MAIN_PROC : process(STR,RST)
    begin
        if RST = '0' then
            DEL_IN_1 <= (others => '0');
            DEL_IN_2 <= (others => '0');
            DEL_OUT_1 <= (others => '0');
            DEL_OUT_2 <= (others => '0');
        elsif STR = '1' then
            --store values
            DEL_IN_1 <= GAIN_OUT(32 downto 16);
            DEL_IN_2 <= DEL_IN_1;

            DEL_OUT_1 <= YAUX;
            DEL_OUT_2 <= DEL_OUT_1; 
        end if;
    end process;

    CLK_PROC : process(CLK,RST)
    begin
        if RST='0' then
            MULT_a0 <= (others => '0');MULT_a1 <= (others => '0');MULT_a2 <= (others => '0');
            SUM_IN <= (others => '0');SUM_FF <= (others => '0');YAUX <= (others => '0');                                           
            SUM_OUT <= (others => '0');MULT_b0 <= (others => '0');MULT_b1 <= (others => '0');
            GAIN_OUT <= (others => '0');YOUT <= (others => '0');
        elsif CLK'event and CLK='1' then
            SUM_OUT <= std_logic_vector(signed(MULT_b1)+signed(MULT_b0)); --F32.16 + F32.16 = F32.16 --48

            MULT_b0 <= std_logic_vector(signed(b0)*signed(DEL_OUT_1)); --F16.16 * F16.0 = F32.16 --48
            MULT_b1 <= std_logic_vector(signed(b1)*signed(DEL_OUT_2)); --F16.16 * F16.0 = F32.16 --48

            YAUX <= std_logic_vector(signed(XIN)-signed(SUM_OUT(31 downto 16)));    --F16.0 - F16.0 = F16.0

            GAIN_OUT <= std_logic_vector(signed(GAIN)*signed(YAUX)); --F16.16 * F16.0 = 32.16

            MULT_a0 <= std_logic_vector(signed(a0)*signed(GAIN_OUT(32 downto 16))); -- F16.16 * F16.0 = F32.16
            MULT_a1 <= std_logic_vector(signed(a1)*signed(DEL_IN_1)); -- F16.16 * F16.0 = F32.16
            MULT_a2 <= std_logic_vector(signed(a2)*signed(DEL_IN_2)); -- F16.16 * F16.0 = F32.16
        
            SUM_FF <= std_logic_vector(signed(MULT_a1)+signed(MULT_a2)); -- F32.16 + F32.16 = F32.16 --48
            SUM_IN <= std_logic_vector(signed(MULT_a0)+signed(SUM_FF)); -- F32.16 + F32.16 = F32.16
            
            YOUT <= SUM_IN(31 downto 16);
        end if;
    end process;
end architecture;