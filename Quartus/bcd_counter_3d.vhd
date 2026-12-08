--Contador BCD de 000 a 999
entity bcd_counter_3d is
    port (
        clk   : in  bit;
        rst   : in  bit;
        ena   : in  bit;
        q_out : out bit_vector(11 downto 0)
    );
end bcd_counter_3d;

architecture structural of bcd_counter_3d is
    -- Contador BCD de una cifra, de 0 a 9--
    component bcd_counter is
        port (
            clk   : in  bit;
            rst   : in  bit;
            ena   : in  bit;
            q_out : out bit_vector(3 downto 0);
            co    : out bit
        );
    end component;
    -- Salidas BCD de unidades, decenas y centenas
    signal q_u, q_t, q_h : bit_vector(3 downto 0);
    -- Acarreos que habilitan la decada siguiente--
    signal co_u, co_t : bit;
begin
    --Las unidades avanzan con la habilitacion de entrada.
    U1 : bcd_counter port map(clk => clk, rst => rst, ena => ena, q_out => q_u, co => co_u);

    --Y, decenas avanzan cuando las unidades completan una cuenta--
    T1 : bcd_counter port map(clk => clk, rst => rst, ena => co_u, q_out => q_t, co => co_t);

    --YY, centenas avanzan cuando las decenas completan una cuenta
    H1 : bcd_counter port map(clk => clk, rst => rst, ena => co_t, q_out => q_h, co => open);

    --Une las tres cifras en el orden centenas, decenas y unidades.
    q_out <= q_h & q_t & q_u;
end structural;