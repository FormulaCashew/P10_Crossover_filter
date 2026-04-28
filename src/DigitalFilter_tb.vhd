library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DigitalFilter_tb is
end DigitalFilter_tb;

architecture sim of DigitalFilter_tb is

    constant clk_hz : integer := 50e6;
    constant clk_period : time := 1 sec / clk_hz;

    signal clk : std_logic := '1';
    signal rst : std_logic := '1';
    signal str : std_logic := '1';
    signal xin : std_logic_vector(15 downto 0):=(others => '0');
    signal yout  : std_logic_vector(47 downto 0):=(others => '0');

begin

    clk <= not clk after clk_period / 2;

    DUT : entity work.DigitalFilter_2
    port map (
        clk => clk,
        rst => rst,
        STR => str,
        XIN => xin,
        YOUT => yout
    );

    SEQUENCER_PROC : process
    begin
        rst <= '0';
        wait for 30 ns;
        rst <= '1';
        wait;
    end process;

    DATA_PROC : process
    begin
        xin <= X"0001";
        wait for 0.5 us;--40 ns;
        xin <= (others => '0');
        wait for 9 us;
    end process;

    STR_PROC : process
    begin
        str <= '0';
        wait for 100 ns;
        str <= '1';
        wait for 40 ns;
        str <= '0';
        wait for 0.5 us;
    end process;

end architecture;