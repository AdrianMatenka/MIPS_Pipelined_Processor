library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity datapath is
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
end;

architecture struct of datapath is
    component flopenr
        port(
            CLK, reset          : in STD_LOGIC;
            EN                  : in STD_LOGIC;
            D                   : in STD_LOGIC_VECTOR(31 downto 0);
            Q                   : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component mux2
        generic (WIDTH : INTEGER := 32);
        port(
            Input1          : in STD_LOGIC_VECTOR(WIDTH - 1 downto 0);
            Input2          : in STD_LOGIC_VECTOR(WIDTH - 1 downto 0);
            MuxControl      : in STD_LOGIC;
            MuxResult       : out STD_LOGIC_VECTOR(WIDTH - 1 downto 0)
        );
    end component;

    component adder is
        port(
            Input1          : in STD_LOGIC_VECTOR(31 downto 0);
            Input2          : in STD_LOGIC_VECTOR(31 downto 0);
            Output          : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component register_file
        port(
            CLK                 : in STD_LOGIC;
            WE3                 : in STD_LOGIC;
            A1, A2, A3          : in STD_LOGIC_VECTOR(4 downto 0);
            WD3                 : in STD_LOGIC_VECTOR(31 downto 0);
            RD1, RD2            : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component sign_extension
        port(
            A                   : in STD_LOGIC_VECTOR(15 downto 0);
            Y                   : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component alu
        port(
            SrcA        : in STD_LOGIC_VECTOR(31 downto 0);
            SrcB        : in STD_LOGIC_VECTOR(31 downto 0);
            ALUControl  : in STD_LOGIC_VECTOR(2 downto 0);
            Zero        : out STD_LOGIC;
            ALUResult   : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component byte_select
        port (
            Input           : in STD_LOGIC_VECTOR(31 downto 0);
            ByteSelect      : in STD_LOGIC_VECTOR(1 downto 0);
            ByteSelected    : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    -- === INTERNAL SIGNALS ===
    -- === FETCH STAGE SIGNALS ===
    signal PCNextF              : STD_LOGIC_VECTOR(31 downto 0);
    signal PCPlus4F             : STD_LOGIC_VECTOR(31 downto 0);
    signal PCF                  : STD_LOGIC_VECTOR(31 downto 0);
    signal InstrF               : STD_LOGIC_VECTOR(31 downto 0);
    signal PCBranchF            : STD_LOGIC_VECTOR(31 downto 0);
    signal PCJumpF              : STD_LOGIC_VECTOR(31 downto 0);

    -- === DECODE STAGE SIGNALS ===
    signal InstrD               : STD_LOGIC_VECTOR(31 downto 0);
    signal PCPlus4D             : STD_LOGIC_VECTOR(31 downto 0);
    signal SignImmD             : STD_LOGIC_VECTOR(31 downto 0);
    signal RtD                  : STD_LOGIC_VECTOR(4 downto 0);
    signal RdD                  : STD_LOGIC_VECTOR(4 downto 0);
    signal SrcAD                : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteDataD           : STD_LOGIC_VECTOR(31 downto 0);
    signal PCJumpD              : STD_LOGIC_VECTOR(31 downto 0);

    -- === EXECUTE STAGE SIGNALS ===
    signal PCPlus4E             : STD_LOGIC_VECTOR(31 downto 0);
    signal SignImmE             : STD_LOGIC_VECTOR(31 downto 0);
    signal RtE                  : STD_LOGIC_VECTOR(4 downto 0);
    signal RdE                  : STD_LOGIC_VECTOR(4 downto 0);
    signal SrcAE                : STD_LOGIC_VECTOR(31 downto 0);
    signal SrcBE                : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteDataE           : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteRegE            : STD_LOGIC_VECTOR(4 downto 0);
    signal ZeroE                : STD_LOGIC;
    signal ALUOutE              : STD_LOGIC_VECTOR(31 downto 0);
    signal PCBranchE            : STD_LOGIC_VECTOR(31 downto 0);
    signal LuiResultE           : STD_LOGIC_VECTOR(31 downto 0);
    signal ALUOutLuiE           : STD_LOGIC_VECTOR(31 downto 0);

    signal RegWriteE            : STD_LOGIC;
    signal MemToRegE            : STD_LOGIC;
    signal MemWriteE            : STD_LOGIC;
    signal BranchE              : STD_LOGIC;
    signal ALUControlE          : STD_LOGIC_VECTOR(2 downto 0);
    signal ALUSrcE              : STD_LOGIC;
    signal RegDstE              : STD_LOGIC;
    signal BranchBneE           : STD_LOGIC;
    signal LoadByteE            : STD_LOGIC;
    signal LuiE                 : STD_LOGIC;

    -- === MEMORY STAGE SIGNALS ===
    signal ZeroM                : STD_LOGIC;
    signal ALUOutM              : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteDataM           : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteRegM            : STD_LOGIC_VECTOR(4 downto 0);
    signal PCBranchM            : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadDataM            : STD_LOGIC_VECTOR(31 downto 0);

    signal RegWriteM            : STD_LOGIC;
    signal MemToRegM            : STD_LOGIC;
    signal MemWriteM            : STD_LOGIC;
    signal BranchM              : STD_LOGIC;
    signal PCSrcM               : STD_LOGIC;
    signal BranchBneM           : STD_LOGIC;
    signal LoadByteM            : STD_LOGIC;

    -- === WRITEBACK STAGE SIGNALS ===
    signal ALUOutW              : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadDataW            : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteRegW            : STD_LOGIC_VECTOR(4 downto 0);
    signal ResultW              : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadDataByteW         : STD_LOGIC_VECTOR(31 downto 0);

    signal RegWriteW            : STD_LOGIC;
    signal MemToRegW            : STD_LOGIC;
    signal LoadByteW            : STD_LOGIC;

begin

    --######### FETCH #########

    pc_mux: mux2 generic map(32) port map(
        Input1     => PCPlus4F,
        Input2     => PCBranchM,
        MuxControl => PCSrcM,
        MuxResult  => PCBranchF
    );

    pc_jump_mux: mux2 generic map(32) port map(
        Input1     => PCBranchF,
        Input2     => PCJumpD,
        MuxControl => JumpD,
        MuxResult  => PCJumpF
    );

    pc_jump_reg_mux: mux2 generic map(32) port map(
        Input1     => PCJumpF,
        Input2     => SrcAD,
        MuxControl => JumpRegD,
        MuxResult  => PCNextF
    );

    pc_register: flopenr port map(
        CLK   => CLK,
        reset => Reset,
        EN    => '1',
        D     => PCNextF,
        Q     => PCF
    );

    ADR_Instr <= PCF;
    InstrF    <= RD_Instr;

    pc_adder: adder port map(
        Input1  => PCF,
        Input2  => X"00000004",
        Output  => PCPlus4F
    );

    pipe_if_id: process(CLK, Reset)
    begin
        if Reset = '1' then
            InstrD   <= (others => '0');
            PCPlus4D <= (others => '0');
        elsif rising_edge(CLK) then
            InstrD   <= InstrF;
            PCPlus4D <= PCPlus4F;
        end if;
    end process;

    --######### DECODE #########

    Opcode      <= InstrD(31 downto 26);
    Funct       <= InstrD(5 downto 0);

    RtD         <= InstrD(20 downto 16);
    RdD         <= InstrD(15 downto 11);

    PCJumpD     <= PCPlus4D(31 downto 28) & InstrD(25 downto 0) & "00";

    register_file_d: register_file port map(
        CLK     => CLK,                     WE3     => RegWriteW,   
        A1      => InstrD(25 downto 21),    A2      => InstrD(20 downto 16),
        A3      => WriteRegW,               WD3     => ResultW,           
        RD1     => SrcAD,                   RD2     => WriteDataD
    );

    sign_extend: sign_extension port map(
        A  => InstrD(15 downto 0),
        Y  => SignImmD
    );

    pipe_id_ie: process(CLK, Reset)
    begin
        if Reset = '1' then
            RegWriteE       <= '0';
            MemToRegE       <= '0';
            MemWriteE       <= '0';
            BranchE         <= '0';
            ALUControlE     <= "000";
            ALUSrcE         <= '0';
            RegDstE         <= '0';
            BranchBneE      <= '0';
            LoadByteE       <= '0';
            LuiE            <= '0';
            SrcAE           <= (others => '0');
            WriteDataE      <= (others => '0');
            RtE             <= (others => '0');
            RdE             <= (others => '0');
            SignImmE        <= (others => '0');
            PCPlus4E        <= (others => '0');
        elsif rising_edge(CLK) then
            RegWriteE       <= RegWriteD;
            MemToRegE       <= MemToRegD;
            MemWriteE       <= MemWriteD;
            BranchE         <= BranchD;
            ALUControlE     <= ALUControlD;
            ALUSrcE         <= ALUSrcD;
            RegDstE         <= RegDstD;
            SrcAE           <= SrcAD;
            WriteDataE      <= WriteDataD;
            RtE             <= RtD;
            RdE             <= RdD;
            SignImmE        <= SignImmD;
            PCPlus4E        <= PCPlus4D;
            BranchBneE      <= BranchBneD;
            LoadByteE       <= LoadByteD;
            LuiE            <= LuiD;
        end if;
    end process;

    --######### EXECUTE #########

    rt_rd_mux: mux2 generic map(5) port map(
        Input1     => RtE,
        Input2     => RdE,
        MuxControl => RegDstE,
        MuxResult  => WriteRegE
    );

    rd2_signimm_mux: mux2 generic map(32) port map(
        Input1     => WriteDataE,
        Input2     => SignImmE,
        MuxControl => ALUSrcE,
        MuxResult  => SrcBE
    );

    LuiResultE      <= SignImmE(15 downto 0) & X"0000";

    alu_inst: alu port map(
        SrcA            => SrcAE,
        SrcB            => SrcBE,
        ALUControl      => ALUControlE,
        Zero            => ZeroE,
        ALUResult       => ALUOutLuiE
    );

    alu_lui_mux: mux2 generic map(32) port map(
        Input1     => ALUOutLuiE,
        Input2     => LuiResultE,
        MuxControl => LuiE,
        MuxResult  => ALUOutE
    );

    signimm_pc_adder: adder port map(
        Input1  => (SignImmE(29 downto 0) & "00"),
        Input2  => PCPlus4E,
        Output  => PCBranchE
    );

    pipe_ie_im: process(CLK, Reset)
    begin
        if Reset = '1' then
            RegWriteM       <= '0';
            MemToRegM       <= '0';
            MemWriteM       <= '0';
            BranchM         <= '0';
            ZeroM           <= '0';
            BranchBneM      <= '0';
            LoadByteM       <= '0';
            ALUOutM         <= (others => '0');
            WriteDataM      <= (others => '0');
            WriteRegM       <= (others => '0');
            PCBranchM       <= (others => '0');
        elsif rising_edge(CLK) then
            RegWriteM       <= RegWriteE;
            MemToRegM       <= MemToRegE;
            MemWriteM       <= MemWriteE;
            BranchM         <= BranchE;
            ZeroM           <= ZeroE;
            ALUOutM         <= ALUOutE;
            WriteDataM      <= WriteDataE;
            WriteRegM       <= WriteRegE;
            PCBranchM       <= PCBranchE;
            BranchBneM      <= BranchBneE;
            LoadByteM       <= LoadByteE;
        end if;
    end process;

    --######### MEMORY #########

    PCSrcM      <= (BranchM and ZeroM) or (BranchBneM and not(ZeroM));
    ADR_Data    <= ALUOutM;
    WD_Data     <= WriteDataM;
    WE_Data     <= MemWriteM;

    pipe_im_iw: process(CLK, Reset)
    begin
        if Reset = '1' then
            RegWriteW       <= '0';
            MemToRegW       <= '0';
            LoadByteW       <= '0';
            ALUOutW         <= (others => '0');
            WriteRegW       <= (others => '0');
        elsif rising_edge(CLK) then
            RegWriteW       <= RegWriteM;
            MemToRegW       <= MemToRegM;
            ALUOutW         <= ALUOutM;
            WriteRegW       <= WriteRegM;
            LoadByteW       <= LoadByteM;
        end if;
    end process;

    --######### WRITEBACK #########
    ReadDataM   <= RD_Data;

    byte_selcet_inst: byte_select port map (
        Input        => ReadDataM,          
        ByteSelect   => ALUOutW(1 downto 0), 
        ByteSelected => ReadDataByteW       
    );

    ReadDataW   <= ReadDataByteW when LoadByteW = '1' else ReadDataM;

    alu_rd_mux: mux2 generic map(32) port map(
        Input1     => ALUOutW,
        Input2     => ReadDataW,
        MuxControl => MemToRegW,
        MuxResult  => ResultW
    );

end struct;