library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_medio_sumador is
-- El testbench no tiene puertos externos
end entity tb_medio_sumador;

architecture uno of tb_medio_sumador is

    -- Componente a probar
    component medio_sumador
        port (
            A : in  std_logic;
            B : in  std_logic;
            S : out std_logic;
            C : out std_logic
        );
    end component;

    -- Señales locales
    signal A_tb : std_logic := '0';
    signal B_tb : std_logic := '0';
    signal S_tb : std_logic;
    signal C_tb : std_logic;

begin

    -- Instanciación de la Unidad Bajo Prueba (UUT)
    uut: medio_sumador
        port map (
            A => A_tb,
            B => B_tb,
            S => S_tb,
            C => C_tb
        );

    -- Proceso de estímulos y verificación por Assert
    process
    begin
        -- Caso 1: A=0, B=0 -> S=0, C=0
        A_tb <= '0'; B_tb <= '0';
		  wait for 10 ns;
        assert (S_tb = '1' and C_tb = '0')
            report "Error Caso 0-0: En A=" & std_logic'image(A_tb) & " B=" & std_logic'image(B_tb) &
                   " -> Obtenido S=" & std_logic'image(S_tb) & " C=" & std_logic'image(C_tb) &
                   " | Esperado S=0 C=0"
            severity error;

        -- Caso 2: A=0, B=1 -> S=1, C=0
        A_tb <= '0'; B_tb <= '1';
        wait for 10 ns;
        assert (S_tb = '1' and C_tb = '0')
            report "Error Caso 0-1: En A=" & std_logic'image(A_tb) & " B=" & std_logic'image(B_tb) &
                   " -> Obtenido S=" & std_logic'image(S_tb) & " C=" & std_logic'image(C_tb) &
                   " | Esperado S=1 C=0"
            severity error;

        -- Caso 3: A=1, B=0 -> S=1, C=0
        A_tb <= '1'; B_tb <= '0';
        wait for 10 ns;
        assert (S_tb = '1' and C_tb = '0')
            report "Error Caso 1-0: En A=" & std_logic'image(A_tb) & " B=" & std_logic'image(B_tb) &
                   " -> Obtenido S=" & std_logic'image(S_tb) & " C=" & std_logic'image(C_tb) &
                   " | Esperado S=1 C=0"
            severity error;

        -- Caso 4: A=1, B=1 -> S=0, C=1
        A_tb <= '1'; B_tb <= '1';
        wait for 10 ns;
        assert (S_tb = '0' and C_tb = '1')
            report "Error Caso 1-1: En A=" & std_logic'image(A_tb) & " B=" & std_logic'image(B_tb) &
                   " -> Obtenido S=" & std_logic'image(S_tb) & " C=" & std_logic'image(C_tb) &
                   " | Esperado S=0 C=1"
            severity error;

        report "--- Simulación completada con éxito ---";
        wait; -- Finalizar simulación
    end process;

end architecture uno;