library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity iir_x_2 is
    port (
        CLK : in std_logic;
        RST : in std_logic;
        STR : in std_logic;
        XIN : in std_logic_vector(15 downto 0);
        YOUT : out std_logic_vector(15 downto 0)
    );
end iir_x_2;

architecture Structural of iir_x_2 is
    component IIR_2 is
        generic(
            a0 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000";
            a1 : std_logic_vector(31 downto 0) := "00000000000000011101100000011001"; --F16.16
            a2 : std_logic_vector(31 downto 0) := "00000000000000010000000000000000"; --F16.16
            GAIN : std_logic_vector(15 downto 0) := "0000000000111110"; --F0.16
            b0 : std_logic_vector(31 downto 0) := "11111111111111100110000110100011"; --F16.16
            b1 : std_logic_vector(31 downto 0) := "00000000000000001011010111110011" --F16.16
        );
        port (
            CLK : in std_logic;
            RST : in std_logic;
            STR : in std_logic;
            XIN : in std_logic_vector(15 downto 0);
            YOUT : out std_logic_vector(15 downto 0)
        );
    end component;

    signal out_iir : std_logic_vector(15 downto 0);

begin

    U01 : IIR_2
    generic map(
        a0 => "00000000000000010000000000000000",
        a1 => "00000000000000100000000000000000",
        a2 => "00000000000000010000000000000000",
        GAIN => open,
        b0 => "11111111111111100000110100000000",
        b1 => "00000000000000001111001111111100"
    )
    port map(
        CLK => CLK,
        RST => RST,
        STR => STR,
        XIN => XIN,
        YOUT => out_iir 
    );

    U02 : IIR_2
    generic map(
        a0 => "00000000000000010000000000000000",
        a1 => "00000000000000100000000000000000",
        a2 => "00000000000000010000000000000000",
        GAIN => open,
        b0 => "11111111111111100001110100000111",
        b1 => "00000000000000001110001111101101"
    )
    port map(
        CLK => CLK,
        RST => RST,
        STR => STR,
        XIN => out_iir,
        YOUT => YOUT 
    );

end architecture;