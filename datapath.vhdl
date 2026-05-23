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

    component mux4
        generic (WIDTH : INTEGER := 32);
        port(
            Input1          : in STD_LOGIC_VECTOR(WIDTH - 1 downto 0);
            Input2          : in STD_LOGIC_VECTOR(WIDTH - 1 downto 0);
            Input3          : in STD_LOGIC_VECTOR(WIDTH - 1 downto 0);
            Input4          : in STD_LOGIC_VECTOR(WIDTH - 1 downto 0);
            MuxControl      : in STD_LOGIC_VECTOR(1 downto 0);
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

    component zero_extension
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
    signal ZeroImmD             : STD_LOGIC_VECTOR(31 downto 0);
    signal ImmD                 : STD_LOGIC_VECTOR(31 downto 0);
    signal RdD                  : STD_LOGIC_VECTOR(4 downto 0);
    signal SrcAD                : STD_LOGIC_VECTOR(31 downto 0);
    signal SrcBD                : STD_LOGIC_VECTOR(31 downto 0);
    signal PCJumpD              : STD_LOGIC_VECTOR(31 downto 0);
    signal PCBranchD            : STD_LOGIC_VECTOR(31 downto 0);
    signal RD1                  : STD_LOGIC_VECTOR(31 downto 0);
    signal RD2                  : STD_LOGIC_VECTOR(31 downto 0);
    signal EqualD               : STD_LOGIC;

    -- === EXECUTE STAGE SIGNALS ===
    signal ImmE                 : STD_LOGIC_VECTOR(31 downto 0);
    signal RdE                  : STD_LOGIC_VECTOR(4 downto 0);
    signal RD1E                 : STD_LOGIC_VECTOR(31 downto 0);
    signal RD2E                 : STD_LOGIC_VECTOR(31 downto 0);
    signal SrcAE                : STD_LOGIC_VECTOR(31 downto 0);
    signal SrcBE                : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteDataE           : STD_LOGIC_VECTOR(31 downto 0);
    signal ALUOutE              : STD_LOGIC_VECTOR(31 downto 0);
    signal LuiResultE           : STD_LOGIC_VECTOR(31 downto 0);
    signal ALUOutLuiE           : STD_LOGIC_VECTOR(31 downto 0);

    signal MemWriteE            : STD_LOGIC;
    signal ALUControlE          : STD_LOGIC_VECTOR(2 downto 0);
    signal ALUSrcE              : STD_LOGIC;
    signal RegDstE              : STD_LOGIC;
    signal LuiE                 : STD_LOGIC;

    -- === MEMORY STAGE SIGNALS ===
    signal ALUOutM              : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteDataM           : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadDataM            : STD_LOGIC_VECTOR(31 downto 0);

    signal MemWriteM            : STD_LOGIC;
    signal LoadByteM            : STD_LOGIC;

    -- === WRITEBACK STAGE SIGNALS ===
    signal ALUOutW              : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadDataW            : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadDataWReg         : STD_LOGIC_VECTOR(31 downto 0);
    signal ResultW              : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadDataByteW        : STD_LOGIC_VECTOR(31 downto 0);

    signal MemToRegW            : STD_LOGIC;
    signal LoadByteW            : STD_LOGIC;

begin

    --######### FETCH #########

    pc_mux: mux2 generic map(32) port map(
        Input1     => PCPlus4F,
        Input2     => PCBranchD,
        MuxControl => PCSrcD,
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
        Input2     => RD1,
        MuxControl => JumpRegD,
        MuxResult  => PCNextF
    );

    pc_register: flopenr port map(
        CLK   => CLK,
        reset => Reset,
        EN    => not StallF,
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
            if FlushD = '1' then
                InstrD   <= (others => '0');
                PCPlus4D <= (others => '0');
            elsif StallD = '0' then
                InstrD   <= InstrF;
                PCPlus4D <= PCPlus4F;
            end if;
        end if;
    end process;

    --######### DECODE #########

    Opcode      <= InstrD(31 downto 26);
    Funct       <= InstrD(5 downto 0);

    RsD         <= InstrD(25 downto 21);
    RtD         <= InstrD(20 downto 16);
    RdD         <= InstrD(15 downto 11);

    PCJumpD     <= PCPlus4D(31 downto 28) & InstrD(25 downto 0) & "00";

    register_file_d: register_file port map(
        CLK     => CLK,                     WE3     => RegWriteW,   
        A1      => InstrD(25 downto 21),    A2      => InstrD(20 downto 16),
        A3      => WriteRegW,               WD3     => ResultW,           
        RD1     => RD1,                     RD2     => RD2
    );

    rd1_mux: mux2 generic map(32) port map(
        Input1     => RD1,
        Input2     => ALUOutM,
        MuxControl => ForwardAD,
        MuxResult  => SrcAD
    );

    rd2_mux: mux2 generic map(32) port map(
        Input1     => RD2,
        Input2     => ALUOutM,
        MuxControl => ForwardBD,
        MuxResult  => SrcBD
    );

    EqualD          <= '1' when SrcAD = SrcBD else '0';
    PCSrcD          <= (BranchD and EqualD) or (BranchBneD and not EqualD);

    sign_extend: sign_extension port map(
        A  => InstrD(15 downto 0),
        Y  => SignImmD
    );

    zero_extend: zero_extension port map(
        A  => InstrD(15 downto 0),
        Y  => ZeroImmD
    );

    imm_mux: mux2 generic map(32) port map(
        Input1     => SignImmD,
        Input2     => ZeroImmD,
        MuxControl => ExtSelD,
        MuxResult  => ImmD
    );

    signimm_pc_adder: adder port map(
        Input1  => (SignImmD(29 downto 0) & "00"),
        Input2  => PCPlus4D,
        Output  => PCBranchD
    );

    pipe_id_ie: process(CLK, Reset)
    begin
        if (Reset = '1') then
            RegWriteE       <= '0';
            MemToRegE       <= '0';
            MemWriteE       <= '0';
            ALUControlE     <= "000";
            ALUSrcE         <= '0';
            RegDstE         <= '0';
            LoadByteE       <= '0';
            LuiE            <= '0';
            RD1E            <= (others => '0');
            RD2E            <= (others => '0');
            RsE             <= (others => '0');
            RtE             <= (others => '0');
            RdE             <= (others => '0');
            ImmE            <= (others => '0');
            
        elsif rising_edge(CLK) then
            if (FlushE = '1') then
                RegWriteE       <= '0';
                MemToRegE       <= '0';
                MemWriteE       <= '0';
                ALUControlE     <= "000";
                ALUSrcE         <= '0';
                RegDstE         <= '0';
                LoadByteE       <= '0';
                LuiE            <= '0';
                RD1E            <= (others => '0');
                RD2E            <= (others => '0');
                RsE             <= (others => '0');
                RtE             <= (others => '0');
                RdE             <= (others => '0');
                ImmE            <= (others => '0');
            else
                RegWriteE       <= RegWriteD;
                MemToRegE       <= MemToRegD;
                MemWriteE       <= MemWriteD;
                ALUControlE     <= ALUControlD;
                ALUSrcE         <= ALUSrcD;
                RegDstE         <= RegDstD;
                RD1E            <= SrcAD;
                RD2E            <= SrcBD;
                RsE             <= RsD;
                RtE             <= RtD;
                RdE             <= RdD;
                ImmE            <= ImmD;
                LoadByteE       <= LoadByteD;
                LuiE            <= LuiD;
            end if;
        end if;
    end process;

    --######### EXECUTE #########

    rt_rd_mux: mux2 generic map(5) port map(
        Input1     => RtE,
        Input2     => RdE,
        MuxControl => RegDstE,
        MuxResult  => WriteRegE
    );

    srcae_mux: mux4 generic map(32) port map(
        Input1     => RD1E,
        Input2     => ResultW,
        Input3     => ALUOutM,
        Input4     => x"00000000",
        MuxControl => ForwardAE,
        MuxResult  => SrcAE
    );

    srcbe_mux: mux4 generic map(32) port map(
        Input1     => RD2E,
        Input2     => ResultW,
        Input3     => ALUOutM,
        Input4     => x"00000000",
        MuxControl => ForwardBE,
        MuxResult  => WriteDataE
    );

    writedata_mux: mux2 generic map(32) port map(
        Input1     => WriteDataE,
        Input2     => ImmE,
        MuxControl => ALUSrcE,
        MuxResult  => SrcBE
    );

    LuiResultE      <= ImmE(15 downto 0) & X"0000";

    alu_inst: alu port map(
        SrcA            => SrcAE,
        SrcB            => SrcBE,
        ALUControl      => ALUControlE,
        Zero            => open,
        ALUResult       => ALUOutLuiE
    );

    alu_lui_mux: mux2 generic map(32) port map(
        Input1     => ALUOutLuiE,
        Input2     => LuiResultE,
        MuxControl => LuiE,
        MuxResult  => ALUOutE
    );

    pipe_ie_im: process(CLK, Reset)
    begin
        if Reset = '1' then
            RegWriteM       <= '0';
            MemToRegM       <= '0';
            MemWriteM       <= '0';
            LoadByteM       <= '0';
            ALUOutM         <= (others => '0');
            WriteDataM      <= (others => '0');
            WriteRegM       <= (others => '0');
        elsif rising_edge(CLK) then
            RegWriteM       <= RegWriteE;
            MemToRegM       <= MemToRegE;
            MemWriteM       <= MemWriteE;
            ALUOutM         <= ALUOutE;
            WriteDataM      <= WriteDataE;
            WriteRegM       <= WriteRegE;
            LoadByteM       <= LoadByteE;
        end if;
    end process;

    --######### MEMORY #########

    ADR_Data    <= ALUOutM;
    WD_Data     <= WriteDataM;
    WE_Data     <= MemWriteM;
    ReadDataM   <= RD_Data;

    pipe_im_iw: process(CLK, Reset)
    begin
        if Reset = '1' then
            RegWriteW       <= '0';
            MemToRegW       <= '0';
            LoadByteW       <= '0';
            ALUOutW         <= (others => '0');
            WriteRegW       <= (others => '0');
            ReadDataWReg    <= (others => '0');
        elsif rising_edge(CLK) then
            RegWriteW       <= RegWriteM;
            MemToRegW       <= MemToRegM;
            ALUOutW         <= ALUOutM;
            WriteRegW       <= WriteRegM;
            LoadByteW       <= LoadByteM;
            ReadDataWReg    <= ReadDataM;
        end if;
    end process;

    --######### WRITEBACK #########

    byte_selcet_inst: byte_select port map (
        Input        => ReadDataWReg,          
        ByteSelect   => ALUOutW(1 downto 0), 
        ByteSelected => ReadDataByteW       
    );

    ReadDataW   <= ReadDataByteW when LoadByteW = '1' else ReadDataWReg;

    alu_rd_mux: mux2 generic map(32) port map(
        Input1     => ALUOutW,
        Input2     => ReadDataW,
        MuxControl => MemToRegW,
        MuxResult  => ResultW
    );

end struct;