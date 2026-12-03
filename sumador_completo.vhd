library IEEE; 
use IEEE.STD_LOGIC_1164.ALL;
 
 entity sumador_completo is 
 port(
		A : in std_logic;
		B : in std_logic;
		Cin : in std_logic;
		Cout : out std_logic;
		S : out std_logic
		);
end sumador_completo;

architecture estructural of sumador_completo is 
component Medio_sumador 
port (
		A: in std_logic;
		B: in std_logic;
		C,S: out std_logic
		); 
end component Medio_sumador;
signal S1 : std_logic;
signal C1 : std_logic;
signal C2 : std_logic;

begin 
HA1: Medio_sumador
        port map (
            A => A,
            B => B,
            S => S1,
            C => C1
        );

    -- Segunda instancia: suma la suma parcial S1 con Cin
    HA2: Medio_sumador
        port map (
            A => S1,
            B => Cin,
            S => S,
            C => C2
        );
	Cout <= C1 or C2;

end architecture estructural;
 