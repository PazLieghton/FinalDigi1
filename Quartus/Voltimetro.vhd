--Voltimetro.vhd es para conectar los bloques de design.
--Los contadores de ventana, los tres canales de medicion, el VGA--
-- Los tres canales comparten la ventana y envían sus lecturas al VGA.
entity Voltimetro is
    port (
        clk_i, rst_i : in bit;
        data_volt_in_i : in bit_vector(2 downto 0); --3 Entradas de muestreo --
        data_volt_out_o : out bit_vector(2 downto 0); -- 3 Salidas realimentacion --
        hs_o, vs_o, red_o, grn_o, blu_o : out bit --Sincronismos y colores del vga--
    );
end Voltimetro;

architecture estructural of Voltimetro is
    signal fin_ventana : bit; --12 Bits salida cada canal
    signal lectura1, lectura2, lectura3 : bit_vector(11 downto 0);
begin
    ventana : entity work.bin_counter(structural)
        port map (
            clk => clk_i,
            rst => rst_i,
            tc  => fin_ventana
        );
		  
    -- Cada canal mide su entada. Comparten fin_ventana para
    -- Coordinar sus lecturas, a la hora de conectar los 3 canales
	 -- El wiring no dan abasto y los valores de voltaje estan mal
	 -- Para re pensar, las conexiones de canales fisicas. (otro wiring)
    canal1 : entity work.canal_medicion(estructural)
        port map (
            clk_i         => clk_i,
            rst_i         => rst_i,
            entrada_i     => data_volt_in_i(0),
            fin_ventana_i => fin_ventana,
            feedback_o    => data_volt_out_o(0),
            lectura_o     => lectura1
        );

    canal2 : entity work.canal_medicion(estructural)
        port map (
            clk_i         => clk_i,
            rst_i         => rst_i,
            entrada_i     => data_volt_in_i(1),
            fin_ventana_i => fin_ventana,
            feedback_o    => data_volt_out_o(1),
            lectura_o     => lectura2
        );

    canal3 : entity work.canal_medicion(estructural)
        port map (
            clk_i         => clk_i,
            rst_i         => rst_i,
            entrada_i     => data_volt_in_i(2),
            fin_ventana_i => fin_ventana,
            feedback_o    => data_volt_out_o(2),
            lectura_o     => lectura3
        );

    -- Envio de las tres lecturas al controlador que dibuja la pantalla.
    pantalla : entity work.Vga_lab(estructural)
        port map (
            clk_i  => clk_i,
            reg1_i => lectura1,
            reg2_i => lectura2,
            reg3_i => lectura3,
            hs_o   => hs_o,
            vs_o   => vs_o,
            red_o  => red_o,
            grn_o  => grn_o,
            blu_o  => blu_o
        );
		  --De hecho, a la hora de compilar salta error porque estan inactivos estos pins
end estructural;
