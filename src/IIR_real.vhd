library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity IIR_real is
    generic(
        a0 : real:= 1.0;
        a1 : real:= 2.0; --F16.16
        a2 : real:= 1.0; --F16.16

        b0 : real:= -1.9111970674260732E+00; --F16.16
        b1 : real:= 9.1497583480143374E-01 --F16.16
    );
    port (
        CLK : in std_logic;
        RST : in std_logic;
        STR : in std_logic;
        XIN : in real;
        YOUT : out real
    );
end entity;

architecture Behavioral of IIR_real is

    constant OUT_GAIN : real := 9.4469184384015075E-04;
    --------------------------------------------------------------------------------------------
    signal DEL_FF_1 :real:=0.0;
    signal DEL_FF_2 :real:=0.0;

    signal MULT_a0 : real:=0.0;
    signal MULT_a1 : real:=0.0;
    signal MULT_a2 : real:=0.0;

    signal SUM_IN : real:=0.0;
    signal SUM_FF : real:=0.0; 

    --signal GAIN_IN : real:=0.0;
    -----------------------------------------------------------------------

    signal YAUX : real:=0.0;
    signal RE_SIZE : real:=0.0;

    signal DEL_RET_1 : real:=0.0;
    signal DEL_RET_2 : real:=0.0;

    signal MULT_b0 : real:=0.0;
    signal MULT_b1 : real:=0.0;

    signal SUM_RET : real:=0.0;
    -----------------------------------------------------------------------


begin
    MAIN_PROC : process(STR,RST)
    begin
        if RST = '0' then
            DEL_FF_1 <= 0.0;
            DEL_FF_2 <= 0.0;
            DEL_RET_1 <= 0.0;
            DEL_RET_2 <= 0.0;
        elsif STR = '1' then
            --store values (its the same bus)
            DEL_FF_1 <= SUM_IN;
            DEL_FF_2 <= DEL_FF_1;

            DEL_RET_1 <= SUM_IN;
            DEL_RET_2 <= DEL_RET_1; 
        end if;
    end process;

    CLK_PROC : process(CLK)
    begin
        if RST = '0' then
            MULT_a0 <= 0.0;MULT_a1 <= 0.0;MULT_a2 <= 0.0;SUM_IN <= 0.0;SUM_FF <= 0.0;YAUX <= 0.0;
            SUM_RET <= 0.0;MULT_b0 <= 0.0;MULT_b1 <= 0.0;YOUT <= 0.0;
        elsif clk'event and clk='1' then

            SUM_IN <= XIN - SUM_RET;

            SUM_RET <= MULT_b0 + MULT_b1;
            MULT_b0 <= b0 * DEL_RET_1; 
            MULT_b1 <= b1 * DEL_RET_2; 

            MULT_a0 <= a0 * SUM_IN;
            MULT_a1 <= a1 * DEL_RET_1;
            MULT_a2 <= a2 * DEL_RET_2;

            SUM_FF <= MULT_a1 +MULT_a2;

            YAUX <= SUM_FF + MULT_a0;

            YOUT <= SUM_IN * OUT_GAIN;
        end if;
    end process;
end architecture;