library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;

entity top is
    port(
        CLK, RESET : in  STD_LOGIC
    );
end top;

architecture struct of top is
    -- Component declaration for the multi-cycle MIPS core
    component mips
        port(
            CLK, Reset          : in  STD_LOGIC;
            -- External data memory interface
            RD_Data             : in  STD_LOGIC_VECTOR(31 downto 0);
            WE_Data             : out STD_LOGIC;
            ADR_Data            : out STD_LOGIC_VECTOR(31 downto 0);
            WD_Data             : out STD_LOGIC_VECTOR(31 downto 0);
            -- External data memory interface
            ADR_Instr           : out STD_LOGIC_VECTOR(31 downto 0);
            RD_Instr            : in  STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    -- Component declaration for the simulation data memory block
    component data_memory
        port(
            CLK, WE     : in  STD_LOGIC;
            A, WD       : in  STD_LOGIC_VECTOR(31 downto 0);
            RD          : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    -- Component declaration for the simulation instruction memory block
    component instr_memory
        port(
            CLK         : in STD_LOGIC;
            A           : in  STD_LOGIC_VECTOR(31 downto 0);
            RD          : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    -- Interconnect signals mapping the processor interface to the data memory bank
    signal sig_RD_data      : STD_LOGIC_VECTOR(31 downto 0);
    signal sig_Adr_data     : STD_LOGIC_VECTOR(31 downto 0);
    signal sig_WD_data      : STD_LOGIC_VECTOR(31 downto 0);
    signal sig_WE_data      : STD_LOGIC;

    -- Interconnect signals mapping the processor interface to the instrction memory bank
    signal sig_RD_instr     : STD_LOGIC_VECTOR(31 downto 0);
    signal sig_Adr_instr    : STD_LOGIC_VECTOR(31 downto 0);

begin
    -- Instantiating the MIPS processor core
    mips_inst: mips port map(
        CLK             => CLK,
        RESET           => RESET,
        RD_Data         => sig_RD_data,
        WE_Data         => sig_WE_data,
        ADR_Data        => sig_Adr_data,
        WD_Data         => sig_WD_data,
        ADR_Instr       => sig_Adr_instr,
        RD_Instr        => sig_RD_instr 
    );

    -- Instantiating the data memory system
    mem_data_inst: data_memory port map(
        CLK     => CLK,
        WE      => sig_WE_data,
        A       => sig_Adr_data,
        WD      => sig_WD_data,
        RD      => sig_RD_data
    );

    -- Instantiating the instruction memory system
    mem_instr_inst: instr_memory port map(
        CLK     => CLK,
        A       => sig_Adr_instr,
        RD      => sig_RD_instr
    );

end struct;