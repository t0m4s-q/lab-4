library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sumador_n is
    generic (
        N : positive := 4  -- Valor genérico por defecto N = 4
    );
    port (
        A    : in  std_logic_vector(N-1 downto 0);
        B    : in  std_logic_vector(N-1 downto 0);
        Cin  : in  std_logic;
        S    : out std_logic_vector(N-1 downto 0);
        Cout : out std_logic
    );
end entity sumador_n;

architecture estructural of sumador_n is

    -- Componente sumador completo de 1 bit del Hito 2
    component sumador_completo
        port (
            A    : in  std_logic;
            B    : in  std_logic;
            Cin  : in  std_logic;
            S    : out std_logic;
            Cout : out std_logic
        );
    end component;

    -- Vector de N+1 acarreos para la cadena de propagación
    signal C : std_logic_vector(N downto 0);

begin

    -- Conexión de los extremos de la cadena de acarreo
    C(0) <= Cin;
    Cout <= C(N);

    -- Generación de hardware iterativo para N etapas
    gen_sumador: for i in 0 to N-1 generate
        stage: sumador_completo
            port map (
                A    => A(i),
                B    => B(i),
                Cin  => C(i),
                S    => S(i),
                Cout => C(i+1)
            );
    end generate gen_sumador;

end architecture estructural;