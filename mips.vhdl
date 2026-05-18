library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mips is
    port(
        CLK, RESET  : in  STD_LOGIC;
        -- External data memory interface
        RD_Data             : in  STD_LOGIC_VECTOR(31 downto 0);
        WE_Data             : out STD_LOGIC;
        ADR_Data            : out STD_LOGIC_VECTOR(31 downto 0);
        WD_Data             : out STD_LOGIC_VECTOR(31 downto 0);
        -- External data memory interface
        ADR_Instr           : out STD_LOGIC_VECTOR(31 downto 0);
        RD_Instr            : in  STD_LOGIC_VECTOR(31 downto 0)
    );
end;

architecture struct of mips is
    -- Component declaration for the instruction decoder and FSM coordinator
    component control_unit
        port(
            -- Inputs
            Opcode              : in STD_LOGIC_VECTOR(5 downto 0);
            Funct               : in STD_LOGIC_VECTOR(5 downto 0);
            -- Outputs
            RegWriteD           : out STD_LOGIC;
            MemToRegD           : out STD_LOGIC;
            MemWriteD           : out STD_LOGIC;
            BranchD             : out STD_LOGIC;
            ALUControlD         : out STD_LOGIC_VECTOR(2 downto 0);
            ALUSrcD             : out STD_LOGIC;
            RegDstD             : out STD_LOGIC;
            JumpD               : out STD_LOGIC;
            BranchBneD          : out STD_LOGIC;
            JumpRegD            : out STD_LOGIC;
            LoadByteD           : out STD_LOGIC;
            LuiD                : out STD_LOGIC
        );
    end component;

    -- Component declaration for the execution datapath elements
    component datapath
        port(
            -- Inputs
            CLK                 : in STD_LOGIC;
            Reset               : in STD_LOGIC;
            -- Signals from Control Unit
            RegWriteD           : in STD_LOGIC;
            MemToRegD           : in STD_LOGIC;
            MemWriteD           : in STD_LOGIC;
            BranchD             : in STD_LOGIC;
            ALUControlD         : in STD_LOGIC_VECTOR(2 downto 0);
            ALUSrcD             : in STD_LOGIC;
            RegDstD             : in STD_LOGIC;
            JumpD               : in STD_LOGIC;
            BranchBneD          : in STD_LOGIC;
            JumpRegD            : in STD_LOGIC;
            LoadByteD           : in STD_LOGIC;
            LuiD                : in STD_LOGIC;
            -- Signals from data memory
            RD_Data             : in STD_LOGIC_VECTOR(31 downto 0);
            ADR_Data            : out STD_LOGIC_VECTOR(31 downto 0);
            WD_Data             : out STD_LOGIC_VECTOR(31 downto 0);
            WE_Data             : out STD_LOGIC;
            -- Signals from instruction memory
            RD_Instr            : in STD_LOGIC_VECTOR(31 downto 0);
            ADR_Instr           : out STD_LOGIC_VECTOR(31 downto 0);
            -- Back to Control Unit
            Opcode              : out STD_LOGIC_VECTOR(5 downto 0);
            Funct               : out STD_LOGIC_VECTOR(5 downto 0)
        );
    end component;

    -- Internal control buses and status flags linking Control Unit and Datapath
    signal RegWriteD           : STD_LOGIC;
    signal MemToRegD           : STD_LOGIC;
    signal MemWriteD           : STD_LOGIC;
    signal BranchD             : STD_LOGIC;
    signal ALUControlD         : STD_LOGIC_VECTOR(2 downto 0);
    signal ALUSrcD             : STD_LOGIC;
    signal RegDstD             : STD_LOGIC;
    signal JumpD               : STD_LOGIC;
    signal BranchBneD          : STD_LOGIC;
    signal JumpRegD            : STD_LOGIC;
    signal LoadByteD           : STD_LOGIC;
    signal LuiD                : STD_LOGIC;
    signal Opcode              : STD_LOGIC_VECTOR(5 downto 0);
    signal Funct               : STD_LOGIC_VECTOR(5 downto 0);

begin

    -- Instantiating the Control Unit
    control_unit1: control_unit
     port map(
        Opcode          => Opcode,
        Funct           => Funct,
        RegWriteD       => RegWriteD,
        MemToRegD       => MemToRegD,
        MemWriteD       => MemWriteD,
        BranchD         => BranchD,
        ALUControlD     => ALUControlD,
        ALUSrcD         => ALUSrcD,
        RegDstD         => RegDstD,
        JumpD           => JumpD,
        BranchBneD      => BranchBneD,
        JumpRegD        => JumpRegD,
        LoadByteD       => LoadByteD,
        LuiD            => LuiD 
    );

    -- Instantiating the execution core (Datapath)
    datapath_inst1: datapath
     port map(
        CLK             => CLK,
        RESET           => RESET,
        RegWriteD       => RegWriteD,
        MemToRegD       => MemToRegD,
        MemWriteD       => MemWriteD,
        BranchD         => BranchD,
        ALUControlD     => ALUControlD,
        ALUSrcD         => ALUSrcD,
        RegDstD         => RegDstD,
        JumpD           => JumpD,
        BranchBneD      => BranchBneD,
        JumpRegD        => JumpRegD,
        LoadByteD       => LoadByteD,
        LuiD            => LuiD,   
        RD_Data         => RD_Data,
        ADR_Data        => ADR_Data,
        WD_Data         => WD_Data,
        WE_Data         => WE_Data,
        RD_Instr        => RD_Instr,
        ADR_Instr       => ADR_Instr,
        Opcode          => Opcode,
        Funct           => Funct
    );

end struct;