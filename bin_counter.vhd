-- Una ventana contiene 3300 bloques de 1024 muestras a 25 MHz.
entity bin_counter is
    port (
        clk : in  bit;
        rst : in  bit;
        tc  : out bit
    );
end bin_counter;

architecture structural of bin_counter is
    signal fin_bloque, fin_decena, ultima_decena : bit;
begin
    --Cuenta 1024 muestras x bloque--
    muestras : entity work.contador_binario10(estructural)
        generic map (LAST => "1111111111") -- 1023
        port map (clk_i => clk, rst_i => rst, ena_i => '1',
                  q_o => open, ultimo_o => fin_bloque);
    --Cuenta diez bloques y genera fin_decena.
    bloques : entity work.bcd_counter(structural)
        port map (clk => clk, rst => rst, ena => fin_bloque,
                  q_out => open, co => fin_decena);
    --Cuenta 330 decenas 0->329
    decenas : entity work.contador_binario10(estructural)
        generic map (LAST => "0101001001") -- 329
        port map (clk_i => clk, rst_i => rst, ena_i => fin_decena,
                  q_o => open, ultimo_o => ultima_decena);
    -- tc activa al terminar el ultimo bloque de la ventana.
    tc <= fin_decena and ultima_decena;
end structural;