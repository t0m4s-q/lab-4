library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_sumador_n is
-- Testbench sin puertos externos
end entity tb_sumador_n;

architecture cinco of tb_sumador_n is

    -- Constante de bits parametrizable 
    constant N : positive := 4;

    -- Declaración del componente bajo prueba (UUT)
    component sumador_n
        generic (
            N : positive := 4
        );
        port (
            A    : in  std_logic_vector(N-1 downto 0);
            B    : in  std_logic_vector(N-1 downto 0);
            Cin  : in  std_logic;
            S    : out std_logic_vector(N-1 downto 0);
            Cout : out std_logic
        );
    end component;

   
    -- component sumador4_bdf
    --     port (
    --         A    : in  std_logic_vector(3 downto 0);
    --         B    : in  std_logic_vector(3 downto 0);
    --         Cin  : in  std_logic;
    --         S    : out std_logic_vector(3 downto 0);
    --         Cout : out std_logic
    --     );
    -- end component;

    -- Señales locales con ancho N
    signal A_tb    : std_logic_vector(N-1 downto 0) := (others => '0');
    signal B_tb    : std_logic_vector(N-1 downto 0) := (others => '0');
    signal Cin_tb  : std_logic := '0';
    signal S_tb    : std_logic_vector(N-1 downto 0);
    signal Cout_tb : std_logic;

begin

    -- Instancia UUT activa (sumador parametrizable)
    uut: sumador_n
        generic map (
            N => N
        )
        port map (
            A    => A_tb,
            B    => B_tb,
            Cin  => Cin_tb,
            S    => S_tb,
            Cout => Cout_tb
        );

    -- Instancia alternativa para verificar sumador4_bdf (descomentar para probar el BDF)
    -- uut_bdf: sumador4_bdf
    --     port map (
    --         A    => A_tb,
    --         B    => B_tb,
    --         Cin  => Cin_tb,
    --         S    => S_tb,
    --         Cout => Cout_tb
    --     );

    -- Proceso de estímulos automatizado con 3 bucles anidados
    process
        variable res_esperado : integer;
        variable vec_esperado : std_logic_vector(N downto 0);
        variable vec_obtenido : std_logic_vector(N downto 0);
    begin
        -- Bucle para operando A (0 a 2^N - 1)
        for a_int in 0 to (2**N - 1) loop
            -- Bucle para operando B (0 a 2^N - 1)
            for b_int in 0 to (2**N - 1) loop
                -- Bucle para acarreo Cin (0 a 1)
                for cin_int in 0 to 1 loop

                    -- Asignar vectores de entrada
                    A_tb <= std_logic_vector(to_unsigned(a_int, N));
                    B_tb <= std_logic_vector(to_unsigned(b_int, N));

                    if cin_int = 1 then
                        Cin_tb <= '1';
                    else
                        Cin_tb <= '0';
                    end if;

                    -- Esperar estabilización del hardware
                    wait for 10 ns;

                    -- Calcular el resultado decimal esperado
                    res_esperado := a_int + b_int + cin_int;
                    vec_esperado := std_logic_vector(to_unsigned(res_esperado, N+1));
                    vec_obtenido := Cout_tb & S_tb;

                    -- Comprobar (Cout & S) contra el resultado esperado
                    assert (vec_obtenido = vec_esperado)
                        report "Error en caso: A=" & integer'image(a_int) &
                               " B=" & integer'image(b_int) &
                               " Cin=" & integer'image(cin_int) &
                               " | Obtenido (Cout & S): " & integer'image(to_integer(unsigned(vec_obtenido))) &
                               " | Esperado: " & integer'image(res_esperado)
                        severity error;

                end loop;
            end loop;
        end loop;

        report "--- VERIFICACION COMPLETA: Todas las pruebas superadas exitosamente para N = " & integer'image(N) & " ---";
        wait;
    end process;

end architecture cinco;