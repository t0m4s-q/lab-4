library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_fsm is
-- Testbench sin puertos externos
end entity tb_fsm;

architecture sim of tb_fsm is

    -- Componente FSM generado en el Hito 3
    component control_acceso_fsm
        port (
            clk       : in  std_logic;
            reset     : in  std_logic;
            validar   : in  std_logic;
            codigo_ok : in  std_logic;
            LED0      : out std_logic;
            LED1      : out std_logic;
            LED2      : out std_logic
        );
    end component;

    signal clk_tb       : std_logic := '0';
    signal reset_tb     : std_logic := '0';
    signal validar_tb   : std_logic := '0';
    signal codigo_ok_tb : std_logic := '0';
    
    signal LED0_tb      : std_logic;
    signal LED1_tb      : std_logic;
    signal LED2_tb      : std_logic;

    constant CLK_PERIOD : time := 20 ns;

begin

    -- Generador de reloj (50 MHz)
    clk_tb <= not clk_tb after CLK_PERIOD / 2;

    -- Instanciación de la Unidad Bajo Prueba (UUT)
    uut: control_acceso_fsm
        port map (
            clk       => clk_tb,
            reset     => reset_tb,
            validar   => validar_tb,
            codigo_ok => codigo_ok_tb,
            LED0      => LED0_tb,
            LED1      => LED1_tb,
            LED2      => LED2_tb
        );

    -- Proceso de estimulación y verificación exhaustiva
    process
    begin
        -- =========================================================================
        -- CASO 1: Reset inicial desde encendido
        -- =========================================================================
        reset_tb <= '1';
        wait for 25 ns;
        reset_tb <= '0';
        wait until rising_edge(clk_tb);
        wait for 2 ns; -- Retardo de estabilización
        
        assert (LED0_tb = '1' and LED1_tb = '0' and LED2_tb = '0')
            report "Error Caso 1: Tras reset la FSM debe estar en ESPERA (LED0=1)"
            severity error;

        -- =========================================================================
        -- CASO 2: Cambios de código sin solicitar validación (validar = '0')
        -- =========================================================================
        codigo_ok_tb <= '1';
        wait for 2 * CLK_PERIOD;
        codigo_ok_tb <= '0';
        wait for 2 * CLK_PERIOD;
        
        assert (LED0_tb = '1' and LED1_tb = '0' and LED2_tb = '0')
            report "Error Caso 2: Cambiar codigo sin validar no debe modificar las salidas"
            severity error;

        -- =========================================================================
        -- CASO 3: Validación de código CORRECTO (codigo_ok = '1')
        -- =========================================================================
        codigo_ok_tb <= '1';
        validar_tb   <= '1';
        wait until rising_edge(clk_tb);
        validar_tb   <= '0'; -- El pulso dura solo 1 ciclo
        wait for 2 ns;
        
        assert (LED0_tb = '0' and LED1_tb = '1' and LED2_tb = '0')
            report "Error Caso 3: Validacion correcta debe pasar a ACEPTADO (LED1=1)"
            severity error;

        -- Mantener sin validar en ACEPTADO
        wait for 3 * CLK_PERIOD;
        assert (LED1_tb = '1')
            report "Error Caso 3b: Debe mantenerse en ACEPTADO si no hay nueva validacion"
            severity error;

        -- =========================================================================
        -- CASO 4: Nueva validación con código INCORRECTO desde ACEPTADO
        -- =========================================================================
        codigo_ok_tb <= '0';
        validar_tb   <= '1';
        wait until rising_edge(clk_tb);
        validar_tb   <= '0';
        wait for 2 ns;
        
        assert (LED0_tb = '0' and LED1_tb = '0' and LED2_tb = '1')
            report "Error Caso 4: Nueva validacion incorrecta debe pasar a RECHAZADO (LED2=1)"
            severity error;

        -- =========================================================================
        -- CASO 5: Nueva validación con código CORRECTO desde RECHAZADO
        -- =========================================================================
        codigo_ok_tb <= '1';
        validar_tb   <= '1';
        wait until rising_edge(clk_tb);
        validar_tb   <= '0';
        wait for 2 ns;
        
        assert (LED0_tb = '0' and LED1_tb = '1' and LED2_tb = '0')
            report "Error Caso 5: Re-validacion correcta desde rechazado debe pasar a ACEPTADO"
            severity error;

        -- =========================================================================
        -- CASO 6: Reset prioritario desde estado ACEPTADO
        -- =========================================================================
        reset_tb <= '1';
        wait until rising_edge(clk_tb);
        wait for 2 ns;
       
        assert (LED0_tb = '1' and LED1_tb = '0' and LED2_tb = '0')
            report "Error Caso 6: Reset desde ACEPTADO debe volver a ESPERA"
            severity error;
				reset_tb <= '0';
        

        -- =========================================================================
        -- CASO 7: Reset prioritario desde estado RECHAZADO
        -- =========================================================================
        codigo_ok_tb <= '0';
        validar_tb   <= '1';
        wait until rising_edge(clk_tb);
        validar_tb   <= '0';
        wait for 2 ns; -- FSM pasa a RECHAZADO
        
        reset_tb <= '1';
        wait until rising_edge(clk_tb);
        wait for 2 ns;
        
        
        assert (LED0_tb = '1' and LED1_tb = '0' and LED2_tb = '0')
            report "Error Caso 7: Reset desde RECHAZADO debe volver a ESPERA"
            severity error;
			reset_tb <= '0';
        report "--- HITO 4: Todas las verificaciones de la FSM pasaron exitosamente ---";
        wait;
    end process;

end architecture sim;