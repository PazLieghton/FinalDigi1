--TB (AI help Deepseek )
entity tb_Voltimetro_toplevel is
end tb_Voltimetro_toplevel;

architecture sim of tb_Voltimetro_toplevel is
    signal clk_i           : bit := '0';
    signal rst_i           : bit := '1';
    signal data_volt_in_i  : bit_vector(2 downto 0) := "000";
    signal data_volt_out_o : bit_vector(2 downto 0);
    signal hs_o, vs_o      : bit;
    signal red_o, grn_o    : bit;
    signal blu_o           : bit;
begin
    -- Reloj de entrada de 50 MHz.
    clk_i <= not clk_i after 10 ns;

    dut : entity work.Voltimetro_toplevel(Voltimetro_toplevel_arq)
        port map (
            clk_i           => clk_i,
            rst_i           => rst_i,
            data_volt_in_i  => data_volt_in_i,
            data_volt_out_o => data_volt_out_o,
            hs_o            => hs_o,
            vs_o            => vs_o,
            red_o           => red_o,
            grn_o           => grn_o,
            blu_o           => blu_o
        );

    stimulus : process
        variable n : natural range 0 to 99 := 0;
    begin
        -- Mantiene el reset durante cinco ciclos.
        wait for 100 ns;
        rst_i <= '0';

        -- Genera patrones de entrada con distintas proporciones de unos.
        loop
            wait until clk_i'event and clk_i = '1';

            if n < 20 then
                data_volt_in_i(0) <= '1';
            else
                data_volt_in_i(0) <= '0';
            end if;

            if n < 50 then
                data_volt_in_i(1) <= '1';
            else
                data_volt_in_i(1) <= '0';
            end if;

            if n < 80 then
                data_volt_in_i(2) <= '1';
            else
                data_volt_in_i(2) <= '0';
            end if;

            if n = 99 then
                n := 0;
            else
                n := n + 1;
            end if;
        end loop;
    end process;
end sim;