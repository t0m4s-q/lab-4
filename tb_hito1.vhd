library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_hito1 is
-- Testbench sin puertos externos
end entity tb_hito1;

architecture sim of tb_hito1 is

    component detector_led
        port (
            clk         : in  std_logic;
            reset       : in  std_logic;
            key_sync    : in  std_logic;
            led0        : out std_logic;
            flanco_puls : out std_logic
        );
    end component;

    signal clk_tb         : std_logic := '0';
    signal reset_tb       : std_logic := '0';
    signal key_sync_tb    : std_logic := '1'; -- Inicia liberado (activo en bajo)
    signal led0_tb        : std_logic;
    signal flanco_puls_tb : std_logic;

    -- Período de reloj CLOCK_50 (20 ns)
    constant CLK_PERIOD : time := 20 ns;

begin

    -- Generador de reloj de 50 MHz
    clk_tb <= not clk_tb after CLK_PERIOD / 2;

    -- Instanciación de la Unidad Bajo Prueba (UUT)
    uut: detector_led
        port map (
            clk         => clk_tb,
            reset       => reset_tb,
            key_sync    => key_sync_tb,
            led0        => led0_tb,
            flanco_puls => flanco_puls_tb
        );

    process
    begin
        -- Reset inicial
        reset_tb <= '1';
        wait for 45 ns; -- Instante asíncrono
        reset_tb <= '0';
        wait until rising_edge(clk_tb);
        wait for 2 ns;
        
        assert (led0_tb = '0') 
            report "Error tras Reset: LED0 debe inicializar en '0'" 
            severity error;

        -- Escenario 1: Pulsación simple de KEY1
        key_sync_tb <= '0'; -- Presionar botón
        wait until rising_edge(clk_tb);
        wait for 2 ns; -- Evaluar tras propagación
        
        assert (led0_tb = '1' and flanco_puls_tb = '1') 
            report "Error Escenario 1: El LED0 no conmuto a '1' o no genero el pulso" 
            severity error;

        -- Escenario 2: Pulsación mantenida (mantenemos presionando durante 3 ciclos)
        wait for 3 * CLK_PERIOD;
        assert (led0_tb = '1' and flanco_puls_tb = '0') 
            report "Error Escenario 2: LED0 debe mantener estado y el pulso debe bajar a '0'" 
            severity error;

        -- Escenario 3: Liberación del pulsador
        key_sync_tb <= '1'; -- Soltar botón
        wait for 2 * CLK_PERIOD;
        assert (led0_tb = '1') 
            report "Error Escenario 3: Al soltar KEY1 el LED0 no debe cambiar" 
            severity error;

        -- Escenario 4: Segunda pulsación sucesiva
        wait for 13 ns; -- Instante no coincidente con el reloj
        key_sync_tb <= '0'; -- Volver a presionar
        wait until rising_edge(clk_tb);
        wait for 2 ns;

        assert (led0_tb = '0' and flanco_puls_tb = '1') 
            report "Error Escenario 4: La segunda pulsacion debe volver LED0 a '0'" 
            severity error;

        -- Soltar pulsador final
        key_sync_tb <= '1';
        wait for 2 * CLK_PERIOD;

        report "--- HITO 1: Todas las aserciones pasaron correctamente ---";
        wait;
    end process;

end architecture sim;