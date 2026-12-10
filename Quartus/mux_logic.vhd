-- Selecciona los caracteres y coordenadas de fuente
--Mux_logic dio dificultades--
library ieee;
use ieee.numeric_bit.all; --libreria para usar bit_vectaor--

entity mux_logic is
    port (
        grupo_x, pixel_y : in bit_vector(9 downto 0); --pos. horizontal y linea actual--
        reg1, reg2, reg3 : in bit_vector(11 downto 0); -- lecturas BCD de los canales--
        char_out         : out bit_vector(3 downto 0); -- codigoo del caracter de ROM--
        font_col, font_row : out bit_vector(2 downto 0) --columna y fila del caracter--
    );
end mux_logic;

architecture structural of mux_logic is
    -- codigos de caracteres definidos en la ROM.
    constant COD_V       : bit_vector(3 downto 0) := "1010";
    constant COD_PUNTO   : bit_vector(3 downto 0) := "1011";
    constant COD_ESPACIO : bit_vector(3 downto 0) := "1100";

    --Cada Indice horizontal representa un grupo de ocho píxeles--
    -- La tabla indicara que columna de la fuente corresponde a cada grupo--
    type tabla_coord is array (0 to 127) of bit_vector(2 downto 0);

    --Convierte la posición dentro de una celda de 20 grupos
    --a una de las ocho columnas de la fuente.
    function columna_celda(local : natural) return natural is
        variable n : unsigned(4 downto 0);
        variable c : bit_vector(2 downto 0);
    begin
        n := to_unsigned(local, 5);
        c(2) := n(4) or (n(3) and (n(2) or n(1)));
        c(1) := ((not n(4)) and n(2) and n(1)) or
                ((not n(4)) and n(3) and (not n(2)) and (not n(1))) or
                (n(4) and (not n(3)) and (not n(2)));
        c(0) := ((not n(4)) and (not n(1)) and (n(2) or n(3))) or
                (n(4) and (not n(3)) and (not n(2)));
        return to_integer(unsigned(c));
    end function;

    -- Crea la tabla que convierte cada grupo horizontal en una columna de la fuente.
    function columnas return tabla_coord is
        --Los grupos fuera del texto apuntan a la columna 0--
        variable tabla : tabla_coord := (others => "000");

        --Posición dentro de una celda de 20 grupos.
        variable local : natural range 0 to 19;

        --columna de la fuente, de 0 a 7.
        variable columna : natural range 0 to 7;
    begin
        --Recorre el área de texto, desde el grupo 5 hasta el 94--
        for x in 5 to 94 loop
            if x < 25 then
                --Primer dígito: grupos 5 a 24.
                local := x - 5;
                columna := columna_celda(local);

            elsif x < 35 then
                --Punto decimal: grupos 25 a 34.
                local := x - 25;

                --Elijo las columnas de la fuente que forman el punto--
                if local < 3 then
                    columna := 0;
                elsif local < 5 then
                    columna := 3;
                elsif local < 7 then
                    columna := 4;
                else
                    columna := 7;
                end if;

            else
                -- segundo digito, tercer digito y V
                --mod 20 reinicia la posición local en cada celda.
					 --devuelve el resto de dividir por 20
                local := (x - 35) mod 20;
                columna := columna_celda(local);
            end if;
            -- Finalmente se guarda la columna como un vector de tres bits--
            tabla(x) := bit_vector(to_unsigned(columna, 3));
        end loop;
        return tabla;
    end function;

    -- Creo la tabla que convierte cada grupo vertical en una fila de la fuente--
    function filas return tabla_coord is
        -- La fila 7 de la ROM está vacía y se usa fuera del caracter.--
        variable tabla : tabla_coord := (others => "111");
    begin
        -- pixel_y se consulta en grupos de ocho líneas.
        --Y cada franja de 200 líneas contiene siete filas visibles de 16 líneas.--
        for y in 0 to 74 loop
            if y mod 25 >= 5 and y mod 25 < 19 then
                --Cada fila de la fuente ocupa dos grupos vert.
                tabla(y) := bit_vector(to_unsigned(((y mod 25) - 5) / 2, 3));
            end if;
        end loop;

        return tabla;
    end function;

    --Tablas constantes para convertir las coordenadas en filas y columnas de la fuente.--
    constant col_rom  : tabla_coord := columnas;
    constant fila_rom : tabla_coord := filas;

    --Lectura del canal que corresndiente a la franja vertical actual--
    signal lectura : bit_vector(11 downto 0);

    -- Coordenadas sin signo para realizar comparaciones.
    signal x, y : unsigned(9 downto 0);
begin
    --Convierte las coordenadas de entrada a valores unsigned
    x <= unsigned(grupo_x);
    y <= unsigned(pixel_y);

    -- Muestra un canal distinto en cada franja de 200 líneas.
    lectura <= reg1 when y < 200 else
               reg2 when y < 400 else
               reg3;

    --En blanco los márgenes y el área debajo de las 600 líneas visibles.--
    char_out <= COD_ESPACIO when y >= 600 or x < 5 or x >= 95 else
                --Elijo los tres dígitos, el punto decimal y la V.
                lectura(11 downto 8) when x < 25 else
                COD_PUNTO when x < 35 else
                lectura(7 downto 4) when x < 55 else
                lectura(3 downto 0) when x < 75 else
                COD_V;

    --Busco la columna de la fuente correspondiente al grupo horizontal
    font_col <= col_rom(to_integer(x(6 downto 0)));

    --Busca la fila de la fuente; los bits 9 a 3 agrupan ocho lnes--
    font_row <= fila_rom(to_integer(y(9 downto 3)));
end architecture structural;