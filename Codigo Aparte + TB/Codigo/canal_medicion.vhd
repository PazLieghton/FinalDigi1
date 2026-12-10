-- canal_medicion -> mide un canal contando las muestras altas.
entity canal_medicion is
    port (
        clk_i, rst_i : in bit; 
        entrada_i : in bit; -- Muestra digital recibida desde red RC
        fin_ventana_i : in bit; 
        feedback_o : out bit; -- realimentacion hacia la red RC.
        lectura_o : out bit_vector(11 downto 0) --Resultado BCD de 12 bits.
    );
end canal_medicion;

architecture estructural of canal_medicion is
    -- Muestra registrada, copia retrasada y señales de fin de bloque.
    signal muestra_q, muestra_sync, ultima_alta, fin_bloque_alto, suma_centesima : bit;
    --senal de reinicio y publicar resultado
    signal borrar_fraccion, publicar, borrar_bcd : bit;
    --Cuenta bloques de 1024 muestras altas.
    signal bloques_altos : bit_vector(3 downto 0);
    --El vsalor BCD que se acumula durante la ventana
    signal cuenta_bcd : bit_vector(11 downto 0);
begin
    --Registra la muestra digital del canal--
    entrada : entity work.sigma_delta(structural)
        port map (
            clk           => clk_i,
            rst           => rst_i,
            data_volt_in  => entrada_i,
            data_volt_out => muestra_q
        );
    --envía el complemento de la muestra registrada a la red RC
    feedback_o <= not muestra_q;
    sincronizar_muestra : entity work.ffd(ffd_arq)
        port map (
            clk => clk_i,
            rst => rst_i,
            d   => muestra_q,
            q   => muestra_sync
        );

    --Reinicia el contador fraccionario al resetear,o terminar la ventana--
    borrar_fraccion <= rst_i or fin_ventana_i;
    --cuenta hasta 1024 muestras altas y señala el fin de cada bloque.
    fraccion : entity work.contador_binario10(estructural)
        generic map (LAST => "1111111111") -- 1023
        port map (
            clk_i    => clk_i,
            rst_i    => borrar_fraccion,
            ena_i    => muestra_sync,
            q_o      => open,
            ultimo_o => ultima_alta
        );
    fin_bloque_alto <= muestra_sync and ultima_alta;
    -- Contador de bloques de 1024 muestras alta
    bloques : entity work.bcd_counter(structural)
        port map (
            clk   => clk_i,
            rst   => borrar_fraccion,
            ena   => fin_bloque_alto,
            q_out => bloques_altos,
            co    => open
        );
    -- Redondea a centesimas y habilita el incremento al completar
    suma_centesima <= fin_bloque_alto and not bloques_altos(3) and bloques_altos(2) and not bloques_altos(1) and not bloques_altos(0);
    borrar_bcd <= rst_i or publicar;

    --Acumulo la lectura en tres dígitos BCD--
    contador : entity work.bcd_counter_3d(structural)
        port map (
            clk   => clk_i,
            rst   => borrar_bcd,
            ena   => suma_centesima,
            q_out => cuenta_bcd
        );

    --Retraso el fin de ventana un ciclo para incluir la ultima muestra--
    retardo_captura : entity work.ffd(ffd_arq)
        port map (
            clk => clk_i,
            rst => rst_i,
            d   => fin_ventana_i,
            q   => publicar
        );

    --Guarda y mantiene el resultado 
    resultado : entity work.reg_12bit(structural)
        port map (
            clk   => clk_i,
            rst   => rst_i,
            ena   => publicar,
            d_in  => cuenta_bcd,
            q_out => lectura_o
        );
end architecture estructural;
