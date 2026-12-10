-- Selección de canal, carácter y coordenadas de fuente.
library ieee;
use ieee.numeric_bit.all;

entity comparador_bin10 is
    generic (
        LIMITE : bit_vector(9 downto 0)
    );
    port (
        valor_i : in bit_vector(9 downto 0);
        menor_o : out bit
    );
end comparador_bin10;

architecture compuertas of comparador_bin10 is
    signal igual_bit : bit_vector(9 downto 0);
begin
    -- Detecta coincidencia de cada bit con el límite.
    igual_bit <= not (valor_i xor LIMITE);

    -- El primer bit diferente, desde el más significativo, determina el resultado.
    menor_o <= (not valor_i(9) and LIMITE(9))
        or (igual_bit(9) and not valor_i(8) and LIMITE(8))
        or (igual_bit(9) and igual_bit(8) and not valor_i(7) and LIMITE(7))
        or (igual_bit(9) and igual_bit(8) and igual_bit(7)
            and not valor_i(6) and LIMITE(6))
        or (igual_bit(9) and igual_bit(8) and igual_bit(7) and igual_bit(6)
            and not valor_i(5) and LIMITE(5))
        or (igual_bit(9) and igual_bit(8) and igual_bit(7) and igual_bit(6)
            and igual_bit(5) and not valor_i(4) and LIMITE(4))
        or (igual_bit(9) and igual_bit(8) and igual_bit(7) and igual_bit(6)
            and igual_bit(5) and igual_bit(4)
            and not valor_i(3) and LIMITE(3))
        or (igual_bit(9) and igual_bit(8) and igual_bit(7) and igual_bit(6)
            and igual_bit(5) and igual_bit(4) and igual_bit(3)
            and not valor_i(2) and LIMITE(2))
        or (igual_bit(9) and igual_bit(8) and igual_bit(7) and igual_bit(6)
            and igual_bit(5) and igual_bit(4) and igual_bit(3) and igual_bit(2)
            and not valor_i(1) and LIMITE(1))
        or (igual_bit(9) and igual_bit(8) and igual_bit(7) and igual_bit(6)
            and igual_bit(5) and igual_bit(4) and igual_bit(3) and igual_bit(2)
            and igual_bit(1) and not valor_i(0) and LIMITE(0));
end architecture compuertas;

library ieee;
use ieee.numeric_bit.all;

entity mux_logic is
    port (
        grupo_x, pixel_y : in bit_vector(9 downto 0);
        reg1, reg2, reg3 : in bit_vector(11 downto 0);
        char_out : out bit_vector(3 downto 0);
        font_col, font_row : out bit_vector(2 downto 0)
    );
end mux_logic;

library ieee;
use ieee.numeric_bit.all;

architecture structural of mux_logic is
    constant COD_V       : bit_vector(3 downto 0) := "1010";
    constant COD_PUNTO   : bit_vector(3 downto 0) := "1011";
    constant COD_ESPACIO : bit_vector(3 downto 0) := "1100";

    type tabla_coord is array (0 to 127) of bit_vector(2 downto 0);

    -- Mapa de grupos horizontales a columnas de la fuente.
    constant col_rom : tabla_coord := (
         0 to   8 => "000",
         9 to  10 => "001",
        11 to  12 => "010",
        13 to  14 => "011",
        15 to  16 => "100",
        17 to  18 => "101",
        19 to  20 => "110",
        21 to  24 => "111",
        25 to  27 => "000",
        28 to  29 => "011",
        30 to  31 => "100",
        32 to  34 => "111",
        35 to  38 => "000",
        39 to  40 => "001",
        41 to  42 => "010",
        43 to  44 => "011",
        45 to  46 => "100",
        47 to  48 => "101",
        49 to  50 => "110",
        51 to  54 => "111",
        55 to  58 => "000",
        59 to  60 => "001",
        61 to  62 => "010",
        63 to  64 => "011",
        65 to  66 => "100",
        67 to  68 => "101",
        69 to  70 => "110",
        71 to  74 => "111",
        75 to  78 => "000",
        79 to  80 => "001",
        81 to  82 => "010",
        83 to  84 => "011",
        85 to  86 => "100",
        87 to  88 => "101",
        89 to  90 => "110",
        91 to  94 => "111",
        95 to 127 => "000"
    );

    -- Mapa de grupos verticales a filas de la fuente.
    constant fila_rom : tabla_coord := (
         0 to   4 => "111",
         5 to   6 => "000",
         7 to   8 => "001",
         9 to  10 => "010",
        11 to  12 => "011",
        13 to  14 => "100",
        15 to  16 => "101",
        17 to  18 => "110",
        19 to  29 => "111",
        30 to  31 => "000",
        32 to  33 => "001",
        34 to  35 => "010",
        36 to  37 => "011",
        38 to  39 => "100",
        40 to  41 => "101",
        42 to  43 => "110",
        44 to  54 => "111",
        55 to  56 => "000",
        57 to  58 => "001",
        59 to  60 => "010",
        61 to  62 => "011",
        63 to  64 => "100",
        65 to  66 => "101",
        67 to  68 => "110",
        69 to 127 => "111"
    );

    signal x_lt_5, x_lt_25, x_lt_35, x_lt_55, x_lt_75, x_lt_95 : bit;
    signal y_lt_200, y_lt_400, y_lt_600 : bit;
    signal canal1_sel, canal2_sel, canal3_sel : bit;
    signal visible, digito1_sel, punto_sel, digito2_sel : bit;
    signal digito3_sel, v_sel : bit;
    signal mask_canal1, mask_canal2, mask_canal3 : bit_vector(11 downto 0);
    signal mask_digito1, mask_punto, mask_digito2 : bit_vector(3 downto 0);
    signal mask_digito3, mask_v, mask_espacio : bit_vector(3 downto 0);
    signal lectura : bit_vector(11 downto 0);
begin
    -- Comparadores construidos con XNOR, AND y OR.
    x_menor_5 : entity work.comparador_bin10(compuertas)
        generic map (LIMITE => "0000000101")
        port map (valor_i => grupo_x, menor_o => x_lt_5);

    x_menor_25 : entity work.comparador_bin10(compuertas)
        generic map (LIMITE => "0000011001")
        port map (valor_i => grupo_x, menor_o => x_lt_25);

    x_menor_35 : entity work.comparador_bin10(compuertas)
        generic map (LIMITE => "0000100011")
        port map (valor_i => grupo_x, menor_o => x_lt_35);

    x_menor_55 : entity work.comparador_bin10(compuertas)
        generic map (LIMITE => "0000110111")
        port map (valor_i => grupo_x, menor_o => x_lt_55);

    x_menor_75 : entity work.comparador_bin10(compuertas)
        generic map (LIMITE => "0001001011")
        port map (valor_i => grupo_x, menor_o => x_lt_75);

    x_menor_95 : entity work.comparador_bin10(compuertas)
        generic map (LIMITE => "0001011111")
        port map (valor_i => grupo_x, menor_o => x_lt_95);

    y_menor_200 : entity work.comparador_bin10(compuertas)
        generic map (LIMITE => "0011001000")
        port map (valor_i => pixel_y, menor_o => y_lt_200);

    y_menor_400 : entity work.comparador_bin10(compuertas)
        generic map (LIMITE => "0110010000")
        port map (valor_i => pixel_y, menor_o => y_lt_400);

    y_menor_600 : entity work.comparador_bin10(compuertas)
        generic map (LIMITE => "1001011000")
        port map (valor_i => pixel_y, menor_o => y_lt_600);

    -- Selección de canal por franja vertical.
    canal1_sel <= y_lt_200;
    canal2_sel <= not y_lt_200 and y_lt_400;
    canal3_sel <= not y_lt_400 and y_lt_600;

    mask_canal1 <= (others => canal1_sel);
    mask_canal2 <= (others => canal2_sel);
    mask_canal3 <= (others => canal3_sel);
    lectura <= (reg1 and mask_canal1)
            or (reg2 and mask_canal2)
            or (reg3 and mask_canal3);

    -- Área de texto y selección de carácter por compuertas.
    visible <= not x_lt_5 and x_lt_95 and y_lt_600;
    digito1_sel <= visible and x_lt_25;
    punto_sel <= visible and not x_lt_25 and x_lt_35;
    digito2_sel <= visible and not x_lt_35 and x_lt_55;
    digito3_sel <= visible and not x_lt_55 and x_lt_75;
    v_sel <= visible and not x_lt_75 and x_lt_95;

    mask_digito1 <= (others => digito1_sel);
    mask_punto <= (others => punto_sel);
    mask_digito2 <= (others => digito2_sel);
    mask_digito3 <= (others => digito3_sel);
    mask_v <= (others => v_sel);
    mask_espacio <= (others => not visible);

    char_out <= (lectura(11 downto 8) and mask_digito1)
             or (COD_PUNTO and mask_punto)
             or (lectura(7 downto 4) and mask_digito2)
             or (lectura(3 downto 0) and mask_digito3)
             or (COD_V and mask_v)
             or (COD_ESPACIO and mask_espacio);

    -- ROM constante de coordenadas de fuente.
    font_col <= col_rom(to_integer(unsigned(grupo_x(6 downto 0))));
    font_row <= fila_rom(to_integer(unsigned(pixel_y(9 downto 3))));
end architecture structural;