library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL; -- Para to_unsigned

entity tb_sumador_completo is
-- El testbench carece de puertos externos
end entity tb_sumador_completo;

architecture dos of tb_sumador_completo is

    -- Componente bajo prueba (UUT)
    component sumador_completo
        port (
            A    : in  std_logic;
            B    : in  std_logic;
            Cin  : in  std_logic;
            S    : out std_logic;
            Cout : out std_logic
        );
    end component;

    -- Señales de prueba
    signal A_tb    : std_logic := '0';
    signal B_tb    : std_logic := '0';
    signal Cin_tb  : std_logic := '0';
    signal S_tb    : std_logic;
    signal Cout_tb : std_logic;

begin

    -- Instanciación del módulo a verificar
    uut: sumador_completo
        port map (
            A    => A_tb,
            B    => B_tb,
            Cin  => Cin_tb,
            S    => S_tb,
            Cout => Cout_tb
        );

    -- Proceso automatizado con bucle for
    process
        variable entradas : std_logic_vector(2 downto 0);
        variable suma_val : integer;
        variable S_esp    : std_logic;
        variable Cout_esp : std_logic;
    begin
        for i in 0 to 7 loop
            -- Convertir el índice i en un vector binario de 3 bits
            entradas := std_logic_vector(to_unsigned(i, 3));
            
            -- Asignación de entradas a las señales del testbench
            A_tb   <= entradas(2);
            B_tb   <= entradas(1);
            Cin_tb <= entradas(0);

            -- Retardo para estabilizar la propagación en los medios sumadores
            wait for 10 ns;

            -- Cálculo matemático simple del resultado esperado
            suma_val := i/4 + (i rem 4)/2 + i rem 2;
            
            if (suma_val = 1 or suma_val = 3) then
                S_esp := '1';
            else
                S_esp := '0';
            end if;

            if (suma_val >= 2) then
                Cout_esp := '1';
            else
                Cout_esp := '0';
            end if;

            -- Verificación con assert
            assert (S_tb = S_esp and Cout_tb = Cout_esp)
                report "Error en caso i=" & integer'image(i) &
                       " (A=" & std_logic'image(A_tb) & 
                       " B=" & std_logic'image(B_tb) & 
                       " Cin=" & std_logic'image(Cin_tb) & ")" &
                       " -> Obtenido: S=" & std_logic'image(S_tb) & " Cout=" & std_logic'image(Cout_tb) &
                       " | Esperado: S=" & std_logic'image(S_esp) & " Cout=" & std_logic'image(Cout_esp)
                severity error;
        end loop;

        report "--- HITO 2: 8  ---";
        wait;
    end process;

end architecture dos;