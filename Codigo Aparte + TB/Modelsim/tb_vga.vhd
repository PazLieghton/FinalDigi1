--La pista que me ayudo a sincronizar la pantalla 
entity tb_vga_sync is
end tb_vga_sync;

architecture sim of tb_vga_sync is
    signal clk_i : bit := '0';
    signal hs_o, vs_o : bit;
    signal red_o, grn_o, blu_o : bit;
begin
    -- Reloj de 25 MHz: período de 40 ns.
    clk_i <= not clk_i after 20 ns;

    dut : entity work.Vga_lab(estructural)
        port map (
            clk_i  => clk_i,
            reg1_i => "000101100101",
            reg2_i => "001001110101",
            reg3_i => "000000000011",
            hs_o   => hs_o,
            vs_o   => vs_o,
            red_o  => red_o,
            grn_o  => grn_o,
            blu_o  => blu_o
        );

    comprobar_hs : process
        variable t_subida_1, t_subida_2 : time;
    begin
        wait until hs_o'event and hs_o = '1';
        t_subida_1 := now;

        wait until hs_o'event and hs_o = '0';
        assert now - t_subida_1 = 3200 ns
            report "Error: ancho inesperado de HS"
            severity error;

        wait until hs_o'event and hs_o = '1';
        t_subida_2 := now;
        assert t_subida_2 - t_subida_1 = 26400 ns
            report "Error: período inesperado de HS"
            severity error;

        report "HS: ancho y período correctos" severity note;
        wait;
    end process;

    comprobar_vs : process
        variable t_subida_1, t_subida_2 : time;
    begin
        wait until vs_o'event and vs_o = '1';
        t_subida_1 := now;

        wait until vs_o'event and vs_o = '0';
        assert now - t_subida_1 = 105600 ns
            report "Error: ancho inesperado de VS"
            severity error;

        wait until vs_o'event and vs_o = '1';
        t_subida_2 := now;
        assert t_subida_2 - t_subida_1 = 16579200 ns
            report "Error: período inesperado de VS"
            severity error;

        report "VS: ancho y período correctos" severity note;
        wait;
    end process;
end sim;