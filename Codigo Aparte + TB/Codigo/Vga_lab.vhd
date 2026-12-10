--VGA 800x600 (Codigo con + Dificultades) 
--Mucha dificultades eso hizo que yo este tanto tiempo intentando arreglar el sincronismo
--Para solucionar tuve que modelar en modelsim.
library ieee;
use ieee.numeric_bit.all;

entity Vga_lab is
    port (
        clk_i : in bit; -- Desde Top_Levl (25Mhz)
        reg1_i, reg2_i, reg3_i : in bit_vector(11 downto 0); --Lecturas de los tres canales.
        hs_o, vs_o : out bit; --Sincronismos horizontal y vertical.
        red_o, grn_o, blu_o : out bit --Componentes digitales de color VGA salidas.
    );
end Vga_lab;

architecture estructural of Vga_lab is
    --horizontal expresada en grupos y posición vertical en líneas.
    signal grupo_x, v : bit_vector(9 downto 0);
    --Signal de fin de grupo, línea y cuadro.
    signal fin_grupo, ultimo_grupo : bit;
    signal fin_linea, fin_cuadro, captura_cuadro : bit;
	 
    -- Copias de las las lecturas que se mantienen estables durante el cuadro.
    signal reg1_frame, reg2_frame, reg3_frame : bit_vector(11 downto 0);

    --Coordenadas columna y fila del caracter en ROM.
    signal font_col, font_row : bit_vector(2 downto 0);
	 
	-- Pulsos sincronismo calculados para la posición actual.
	
    signal hs, vs: bit;
	 -- Bit de imagen de la ROM para pixel actual.
    signal punto_rom : bit;
	 -- Eljo el char de la fuente: dígito, punto, V o espacio.
    signal caracter : bit_vector(3 downto 0);
	 
begin
	 --[BARRIDO HORIZONTAL] clk_i → tiempo_grupo → fin_grupo → horizontal → grupo_x
    -- Cada grupo equivale a ocho píxeles.
    --LAST=4 = 0100 produce cinco ciclos por grupo. 
	 --5 ciclos del reloj de 25 MHz = mismo tiempo que 8 píxeles a 40 MHz (132 × 8 = 1056)
    tiempo_grupo : entity work.contador_binario10(estructural)
        generic map (LAST => "0000000100") 
        port map (
            clk_i    => clk_i,
            rst_i    => '0',
            ena_i    => '1',
            q_o      => open, --ignoro valor numerico 
            ultimo_o => fin_grupo
        );

    --132 grupos horizontales por linea(0 a 131-> 0010000011 Dec).
    -- Avanza una vez cada vez que termina un grupo...
    horizontal : entity work.contador_binario10(estructural)
        generic map (LAST => "0010000011")
        port map (
            clk_i    => clk_i,
            rst_i    => '0',
            ena_i    => fin_grupo,
            q_o      => grupo_x,
            ultimo_o => ultimo_grupo --131
        );

    --EOL -> termina grupo
    fin_linea <= fin_grupo and ultimo_grupo;

    --Vertical contador -> (0 a 627)
    vertical : entity work.contador_binario10(estructural)
        generic map (LAST => "1001110011")
        port map (
            clk_i    => clk_i,
            rst_i    => '0',
            ena_i    => fin_linea,
            q_o      => v,
            ultimo_o => fin_cuadro
        );

    --Ventanas de sincronismo.
    -- HS: 105–120; VS: 601–604.
    hs <= (not grupo_x(9) and not grupo_x(8) and not grupo_x(7)
           and grupo_x(6) and grupo_x(5))
          and ((not grupo_x(4) and grupo_x(3)
                and (grupo_x(2) or grupo_x(1) or grupo_x(0)))
               or (grupo_x(4) and not grupo_x(3) and not grupo_x(2))
               or (grupo_x(4) and grupo_x(3) and not grupo_x(2)
                   and not grupo_x(1) and not grupo_x(0)));
    vs <= v(9) and not v(8) and not v(7) and v(6) and not v(5)
          and v(4) and v(3)
          and ((not v(2) and (v(1) or v(0)))
               or (v(2) and not v(1) and not v(0)));

    captura_cuadro <= fin_linea and fin_cuadro;

    -- Guarda lectura de canal 1,2,3 hasta siguiente frame
    frame1 : entity work.reg_12bit(structural)
        port map (
            clk   => clk_i,
            rst   => '0',
            ena   => captura_cuadro,
            d_in  => reg1_i,
            q_out => reg1_frame
        );

    frame2 : entity work.reg_12bit(structural)
        port map (
            clk   => clk_i,
            rst   => '0',
            ena   => captura_cuadro,
            d_in  => reg2_i,
            q_out => reg2_frame
        );

    frame3 : entity work.reg_12bit(structural)
        port map (
            clk   => clk_i,
            rst   => '0',
            ena   => captura_cuadro,
            d_in  => reg3_i,
            q_out => reg3_frame
        );

    --Selecciona el caracter r y su posición en la fuente según
    -- las coordenadas y la lectura guardada de cada canal.
    texto : entity work.mux_logic(structural)
        port map (
            grupo_x  => grupo_x,
            pixel_y  => v,
            reg1     => reg1_frame,
            reg2     => reg2_frame,
            reg3     => reg3_frame,
            char_out => caracter,
            font_col => font_col,
            font_row => font_row
        );
	--Accede a la rom y saca el caracter
    fuente : entity work.ROM(ROM_arq)
        port map (
            clk          => clk_i,
            char_address => caracter,
            font_col     => font_col,
            font_row     => font_row,
            data_out     => punto_rom
        );

    -- Retardo de los sincronismos un ciclo para alinearlos con el pixelll de la ROM.
    ret_hs : entity work.ffd(ffd_arq)
        port map (clk => clk_i, rst => '0', d => hs, q => hs_o);

    ret_vs : entity work.ffd(ffd_arq)
        port map (clk => clk_i, rst => '0', d => vs, q => vs_o);

    -- Enviado deel mismo pixl l a los tres colores hago el texto blanco!
    red_o <= punto_rom;
    grn_o <= punto_rom;
    blu_o <= punto_rom;
end architecture estructural;