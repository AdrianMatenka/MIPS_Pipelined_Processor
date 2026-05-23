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
            LuiD                : out STD_LOGIC;
            ExtSelD             : out STD_LOGIC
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
            ExtSelD             : in STD_LOGIC;
            -- Signals from data memory
            RD_Data             : in STD_LOGIC_VECTOR(31 downto 0);
            ADR_Data            : out STD_LOGIC_VECTOR(31 downto 0);
            WD_Data             : out STD_LOGIC_VECTOR(31 downto 0);
            WE_Data             : out STD_LOGIC;
            -- Signals from instruction memory
            RD_Instr            : in STD_LOGIC_VECTOR(31 downto 0);
            ADR_Instr           : out STD_LOGIC_VECTOR(31 downto 0);
            -- Signals from Hazard Unit
            StallF              : in STD_LOGIC;
            StallD              : in STD_LOGIC;
            ForwardAD           : in STD_LOGIC;
            ForwardBD           : in STD_LOGIC;
            FlushE              : in STD_LOGIC;
            ForwardAE           : in STD_LOGIC_VECTOR(1 downto 0);
            ForwardBE           : in STD_LOGIC_VECTOR(1 downto 0);
            FlushD              : in STD_LOGIC;
            -- Back to Control Unit
            Opcode              : out STD_LOGIC_VECTOR(5 downto 0);
            Funct               : out STD_LOGIC_VECTOR(5 downto 0);
            -- Back to Hazard Unit
            PCSrcD              : out STD_LOGIC;
            RsD                 : out STD_LOGIC_VECTOR(4 downto 0);
            RtD                 : out STD_LOGIC_VECTOR(4 downto 0);
            RsE                 : out STD_LOGIC_VECTOR(4 downto 0);
            RtE                 : out STD_LOGIC_VECTOR(4 downto 0);
            WriteRegE           : out STD_LOGIC_VECTOR(4 downto 0);
            WriteRegM           : out STD_LOGIC_VECTOR(4 downto 0);
            WriteRegW           : out STD_LOGIC_VECTOR(4 downto 0);
            RegWriteE           : out STD_LOGIC;
            RegWriteM           : out STD_LOGIC;
            RegWriteW           : out STD_LOGIC;
            MemToRegE           : out STD_LOGIC;
            MemToRegM           : out STD_LOGIC;
            LoadByteE           : out STD_LOGIC
            );
    end component;

    component hazard_unit
        port(
            -- Inputs
            CLK                 : in STD_LOGIC;
            RESET               : in STD_LOGIC;
            -- Signals from control unit
            BranchD             : in STD_LOGIC;
            MemToRegE           : in STD_LOGIC;
            MemToRegM           : in STD_LOGIC;
            RegWriteE           : in STD_LOGIC;
            RegWriteM           : in STD_LOGIC;
            RegWriteW           : in STD_LOGIC;
            BranchBneD          : in STD_LOGIC;
            JumpRegD            : in STD_LOGIC;
            JumpD               : in STD_LOGIC;
            -- Signals from datpath
            LoadByteE           : in STD_LOGIC;
            PCSrcD              : in STD_LOGIC;
            RsD                 : in STD_LOGIC_VECTOR(4 downto 0);
            RtD                 : in STD_LOGIC_VECTOR(4 downto 0);
            RsE                 : in STD_LOGIC_VECTOR(4 downto 0);
            RtE                 : in STD_LOGIC_VECTOR(4 downto 0);
            WriteRegE           : in STD_LOGIC_VECTOR(4 downto 0);
            WriteRegM           : in STD_LOGIC_VECTOR(4 downto 0);
            WriteRegW           : in STD_LOGIC_VECTOR(4 downto 0);
            -- Outputs
            StallF              : out STD_LOGIC;
            StallD              : out STD_LOGIC;
            ForwardAD           : out STD_LOGIC;
            ForwardBD           : out STD_LOGIC;
            FlushE              : out STD_LOGIC;
            ForwardAE           : out STD_LOGIC_VECTOR(1 downto 0);
            ForwardBE           : out STD_LOGIC_VECTOR(1 downto 0);
            FlushD              : out STD_LOGIC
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
    signal LoadByteE           : STD_LOGIC;
    signal BranchBneD          : STD_LOGIC;
    signal JumpRegD            : STD_LOGIC;
    signal LoadByteD           : STD_LOGIC;
    signal LuiD                : STD_LOGIC;
    signal ExtSelD             : STD_LOGIC;
    signal Opcode              : STD_LOGIC_VECTOR(5 downto 0);
    signal Funct               : STD_LOGIC_VECTOR(5 downto 0);
    signal StallF              : STD_LOGIC;
    signal StallD              : STD_LOGIC;
    signal ForwardAD           : STD_LOGIC;
    signal ForwardBD           : STD_LOGIC;
    signal FlushE              : STD_LOGIC;
    signal ForwardAE           : STD_LOGIC_VECTOR(1 downto 0);
    signal ForwardBE           : STD_LOGIC_VECTOR(1 downto 0);
    signal FlushD              : STD_LOGIC;
    signal MemToRegE           : STD_LOGIC;
    signal MemToRegM           : STD_LOGIC;
    signal RegWriteE           : STD_LOGIC;
    signal RegWriteM           : STD_LOGIC;
    signal RegWriteW           : STD_LOGIC;
    signal PCSrcD              : STD_LOGIC;
    signal RsD                 : STD_LOGIC_VECTOR(4 downto 0);
    signal RtD                 : STD_LOGIC_VECTOR(4 downto 0);
    signal RsE                 : STD_LOGIC_VECTOR(4 downto 0);
    signal RtE                 : STD_LOGIC_VECTOR(4 downto 0);
    signal WriteRegE           : STD_LOGIC_VECTOR(4 downto 0);
    signal WriteRegM           : STD_LOGIC_VECTOR(4 downto 0);
    signal WriteRegW           : STD_LOGIC_VECTOR(4 downto 0);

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
        LuiD            => LuiD,
        ExtSelD         => ExtSelD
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
        ExtSelD         => ExtSelD,
        RD_Data         => RD_Data,
        ADR_Data        => ADR_Data,
        WD_Data         => WD_Data,
        WE_Data         => WE_Data,
        RD_Instr        => RD_Instr,
        ADR_Instr       => ADR_Instr,
        StallF          => StallF,
        StallD          => StallD,
        ForwardAD       => ForwardAD,
        ForwardBD       => ForwardBD,
        FlushE          => FlushE,
        ForwardAE       => ForwardAE,
        ForwardBE       => ForwardBE,
        FlushD          => FlushD,
        Opcode          => Opcode,
        Funct           => Funct,
        PCSrcD          => PCSrcD,
        RsD             => RsD,
        RtD             => RtD,
        RsE             => RsE,
        RtE             => RtE,
        WriteRegE       => WriteRegE,
        WriteRegM       => WriteRegM,
        WriteRegW       => WriteRegW,
        RegWriteE       => RegWriteE,
        RegWriteM       => RegWriteM,
        RegWriteW       => RegWriteW,
        MemToRegE       => MemToRegE,
        MemToRegM       => MemToRegM,
        LoadByteE       => LoadByteE
    );

    hazard_unit_inst: hazard_unit
     port map(
        CLK             => CLK,
        RESET           => RESET,
        BranchD         => BranchD,
        MemToRegE       => MemToRegE,
        MemToRegM       => MemToRegM,
        RegWriteE       => RegWriteE,
        RegWriteM       => RegWriteM,
        RegWriteW       => RegWriteW,
        BranchBneD      => BranchBneD,
        JumpRegD        => JumpRegD,
        JumpD           => JumpD,
        LoadByteE       => LoadByteE,
        PCSrcD          => PCSrcD,
        RsD             => RsD,
        RtD             => RtD,
        RsE             => RsE,
        RtE             => RtE,
        WriteRegE       => WriteRegE,
        WriteRegM       => WriteRegM,
        WriteRegW       => WriteRegW,
        StallF          => StallF,
        StallD          => StallD,
        ForwardAD       => ForwardAD,
        ForwardBD       => ForwardBD,
        FlushE          => FlushE,
        ForwardAE       => ForwardAE,
        ForwardBE       => ForwardBE,
        FlushD          => FlushD
    );

end struct;