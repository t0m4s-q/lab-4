library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity detector_led is
    port (
        clk         : in  std_logic; -- CLOCK_50
        reset       : in  std_logic; -- Reset síncrono activo en alto
        key_sync    : in  std_logic; -- Entrada sincronizada (KEY1 activo en bajo)
        led0        : out std_logic; -- Salida hacia el LED0
        flanco_puls : out std_logic  -- Pulso de 1 ciclo (reutilizable para Hito 5)
    );
end entity detector_led;

architecture comportamiento of detector_led is
    signal key_inv   : std_logic;
    signal key_d1    : std_logic := '0';
    signal pulso_reg : std_logic;
    signal led0_reg  : std_logic := '0';
begin

    -- Inversión de polaridad: KEY1 presionado ('0') pasa a ser '1'
    key_inv <= not key_sync;

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                key_d1    <= '0';
                led0_reg  <= '0';
                pulso_reg <= '0';
            else
                -- Registro del estado anterior para detectar el flanco
                key_d1 <= key_inv;

                -- Detección de flanco ascendente: estado actual '1' y previo '0'
                if (key_inv = '1' and key_d1 = '0') then
                    pulso_reg <= '1';
                    led0_reg  <= not led0_reg; -- Conmutar LED0 una sola vez
                else
                    pulso_reg <= '0';
                end if;
            end if;
        end if;
    end process;

    flanco_puls <= pulso_reg;
    led0        <= led0_reg;

end architecture comportamiento;