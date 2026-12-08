-- Contador BCD de una cifra, con enable  y Carry.
entity bcd_counter is
    port (
        clk   : in bit;
        rst   : in bit;
        ena   : in bit;
        q_out : out bit_vector(3 downto 0); --BCD actual
        co    : out bit --Carry para siguiente decada
    );
end bcd_counter;

architecture structural of bcd_counter is
    component ffd is
        port (
            clk : in bit;
            rst : in bit;
            d   : in bit;
            q   : out bit
        );
    end component;

    -- Estado actual, próximo estado y lass señales que habilitan cada bit--
    signal q_int : bit_vector(3 downto 0);
    signal d_int : bit_vector(3 downto 0);
    signal t_int : bit_vector(3 downto 0);

    --Indica que el dígito actual vale nueve--
    signal es_nueve : bit;
    --Reset externo combinado con el retorno de nueve a cero--
    signal rst_int : bit;
begin
    -- Al llegar a nueve y estar habilitado-> return a cero y genera carry.
    es_nueve <= q_int(3) and not q_int(2) and not q_int(1) and q_int(0);
    rst_int <= rst or (ena and es_nueve);
    co <= ena and es_nueve;

    -- Enable la conmutación de cada bit durante el conteo binario--
    t_int(0) <= ena;
    t_int(1) <= q_int(0) and ena;
    t_int(2) <= q_int(1) and q_int(0) and ena;
    t_int(3) <= q_int(2) and q_int(1) and q_int(0) and ena;
    -- Calcula el prox valor: cada bit conmuta cuando t_int lo enable--
    d_int(0) <= q_int(0) xor t_int(0);
    d_int(1) <= q_int(1) xor t_int(1);
    d_int(2) <= q_int(2) xor t_int(2);
    d_int(3) <= q_int(3) xor t_int(3);

    -- Guarda cada bit del contador en un FFD--
    ffd0 : ffd port map(clk => clk, rst => rst_int, d => d_int(0), q => q_int(0));
    ffd1 : ffd port map(clk => clk, rst => rst_int, d => d_int(1), q => q_int(1));
    ffd2 : ffd port map(clk => clk, rst => rst_int, d => d_int(2), q => q_int(2));
    ffd3 : ffd port map(clk => clk, rst => rst_int, d => d_int(3), q => q_int(3));

    --Cocinado!! el dígito BCD actual.
    q_out <= q_int;
end structural;