library IEEE; 
use IEEE.STD_LOGIC_1164.ALL;

entity medio_sumador is 
port (
		A: in std_logic;
		B: in std_logic;
		C,S: out std_logic
		
); 
end entity medio_sumador;


architecture comportamiento of medio_sumador is
begin 
	S<= A xor B;
	C<= A and B;
	end architecture comportamiento;
	
