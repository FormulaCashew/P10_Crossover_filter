--library IEEE;
--use IEEE.std_logic_1164.all;
--
--entity CoefficientsROM is
--	port (
--	SEL : in std_logic_vector(4 downto 0);
--	BOUT: out std_logic_vector(31 downto 0)
--		);
--end CoefficientsROM;
--
--architecture DataFlow of CoefficientsROM is
--begin
--	with SEL select BOUT <=	
--		X"000000A4"  when "00000" ,
--		X"000000CC"  when "00001" ,
--		X"00000127"  when "00010" ,
--		X"000001BD"  when "00011" ,
--		X"00000294"  when "00100" ,
--		X"000003AA"  when "00101" ,
--		X"000004FC"  when "00110" ,
--		X"0000067F"  when "00111" ,
--		X"00000824"  when "01000" ,
--		X"000009D9"  when "01001" ,
--		X"00000B88"  when "01010" ,
--		X"00000D1C"  when "01011" ,
--		X"00000E7E"  when "01100" ,
--		X"00000F9B"  when "01101" ,
--		X"00001063"  when "01110" ,
--		X"000010CA"  when "01111" ,
--		X"000010CA"  when "10000" ,
--		X"00001063"  when "10001" ,
--		X"00000F9B"  when "10010" ,
--		X"00000E7E"  when "10011" ,
--		X"00000D1C"  when "10100" ,
--		X"00000B88"  when "10101" ,
--		X"000009D9"  when "10110" ,
--		X"00000824"  when "10111" ,
--		X"0000067F"  when "11000" ,
--		X"000004FC"  when "11001" ,
--		X"000003AA"  when "11010" ,
--		X"00000294"  when "11011" ,
--		X"000001BD"  when "11100" ,
--		X"00000127"  when "11101" ,
--		X"000000CC"  when "11110" ,
--		X"000000A4"  when others;
--end DataFlow; 
--
--
library IEEE;
use IEEE.std_logic_1164.all;

entity CoefficientsROM is
	port (
	SEL : in std_logic_vector(3 downto 0);
	QOUT: out std_logic_vector(31 downto 0)
		);
end CoefficientsROM;

architecture DataFlow of CoefficientsROM is
begin
	process(SEL)	
	begin  
		case SEL is
		when "0000" => QOUT <= "11111111111111111111111100010101" ;
		when "0001" => QOUT <= "11111111111111111111111011110100" ;
		when "0010" => QOUT <= "00000000000000000000000000000000" ;
		when "0011" => QOUT <= "00000000000000000000010101110011" ;
		when "0100" => QOUT <= "00000000000000000001000100111010" ;	  
		when "0101" => QOUT <= "00000000000000000010000101000001" ;
		when "0110" => QOUT <= "00000000000000000010111101110110" ;
		when "0111" => QOUT <= "00000000000000000011010100100101" ;
		when "1000" => QOUT <= "00000000000000000010111101110110" ;
		when "1001" => QOUT <= "00000000000000000010000101000001" ;
		when "1010" => QOUT <= "00000000000000000001000100111010" ;
		when "1011" => QOUT <= "00000000000000000000010101110011" ;
		when "1100" => QOUT <= "00000000000000000000000000000000" ;
		when "1101" => QOUT <= "11111111111111111111111011110100" ;
		when "1110" => QOUT <= "11111111111111111111111100010101" ;
		when OTHERS => QOUT <= "00000000000000000000000000000000" ;
		end case;
	end process;	
				
end DataFlow;