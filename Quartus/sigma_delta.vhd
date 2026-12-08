--Sigma_delta es un biestable que registra el nivel digital recibido desde la red RC.
entity sigma_delta is
    port (
        clk           : in bit; --25Mhz (Voltimetro_toplevel)--
        rst           : in bit; --Reset sincro. activo en alto.--
        data_volt_in  : in bit; -- Logic level desde circuito RC.
        data_volt_out : out bit --Muestra
    );
end sigma_delta;

architecture structural of sigma_delta is
    component ffd is
        port (
            clk : in bit;
            rst : in bit;
            d   : in bit;
            q   : out bit
        );
    end component;
begin
--FFD registra entrada para el cada flanco ascendente del clk
--muestra queda en data_volt_out hasta el siguiente flanco y rst la pone en cero.
--Registra, reinicia.
ffd_inst : ffd
        port map (
            clk => clk,
            rst => rst,
            d   => data_volt_in,
            q   => data_volt_out
        );
end structural;