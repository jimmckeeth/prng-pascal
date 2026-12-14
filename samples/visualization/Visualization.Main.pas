unit Visualization.Main;

interface

uses
  System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Objects, FMX.Layouts,
  FMX.StdCtrls, FMX.Edit, FMX.ListBox, FMX.Memo, FMX.ScrollBox,
  Holon.PRNG, Visualization.Model;

type
  TVisualizationForm = class(TForm)
  private
    FSidebar: TVertScrollBox;
    FMain, FTracePanel, FTools, FLCGPanel: TLayout;
    FPlot: TPaintBox;
    FSeed, FCount, FParam, FA, FC, FM, FShift, FBits: TEdit;
    FPreset: TComboBox;
    FParamLabel, FTitle, FStatus, FDescription: TText;
    FCode, FTrace: TMemo;
    FModeButtons: array[0..3] of TRectangle;
    FAlgoButtons: array[0..GeneratorCount-1] of TRectangle;
    FStepButton, FTenButton, FCodeButton, FSpinButton, FViewButton,
      FPlanesButton, FResetButton: TRectangle;
    FGenerator: TCustomPRNG;
    FBitmap: TBitmap;
    FValues: TArray<UInt32>;
    FTraceLines: TStringList;
    FTimer: TTimer;
    FMode, FAlgorithm, FIteration, FTraceEvents, FPoints: Integer;
    FScale, FYaw, FPitch, FZoom: Double;
    FDragging, FReady, FDirty: Boolean;
    FLastMouse: TPointF;
    function AddText(Parent: TFmxObject; const S: string;
      X,Y,W,H: Single; Size: Single = 13): TText;
    function AddButton(Parent: TFmxObject; const S: string;
      X,Y,W,H: Single; Handler: TNotifyEvent; Tag: Integer = 0): TRectangle;
    function AddEdit(Parent: TFmxObject; const S: string;
      X,Y,W: Single): TEdit;
    procedure ModeClick(Sender: TObject);
    procedure AlgoClick(Sender: TObject);
    procedure ApplyClick(Sender: TObject);
    procedure RandomClick(Sender: TObject);
    procedure PresetChange(Sender: TObject);
    procedure StepClick(Sender: TObject);
    procedure ResetClick(Sender: TObject);
    procedure CodeClick(Sender: TObject);
    procedure SpinClick(Sender: TObject);
    procedure ViewClick(Sender: TObject);
    procedure PlanesClick(Sender: TObject);
    procedure Tick(Sender: TObject);
    procedure PaintPlot(Sender: TObject; Canvas: TCanvas);
    procedure ResizePlot(Sender: TObject);
    procedure MouseDownPlot(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X,Y: Single);
    procedure MouseMovePlot(Sender: TObject; Shift: TShiftState; X,Y: Single);
    procedure MouseUpPlot(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X,Y: Single);
    procedure MouseWheelPlot(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; var Handled: Boolean);
    procedure TraceValue(const Code: string; Value: UInt64);
    procedure Rebuild;
    procedure Render;
    procedure UpdateMode;
    function Project(X,Y,Z: Double): TPointF;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure RunSmokeTests(const LogFile: string);
  end;

var
  VisualizationForm: TVisualizationForm;

implementation

uses Holon.PRNG.LCG;

const
  Background = TAlphaColor($FF101214);
  PanelColor = TAlphaColor($FF1D2125);
  Accent = TAlphaColor($FF00E7BF);
  Selected = TAlphaColor($FFD92ACB);
  Muted = TAlphaColor($FFABB5BF);
  ModeNames: array[0..3] of string = ('Scatter', 'Bit Planes', '3D Lattice', 'Step Trace');

function TVisualizationForm.AddText(Parent: TFmxObject; const S: string;
  X,Y,W,H: Single; Size: Single): TText;
begin
  Result := TText.Create(Self);
  Result.Parent := Parent;
  Result.SetBounds(X,Y,W,H);
  Result.Text := S;
  Result.TextSettings.Font.Size := Size;
  Result.TextSettings.FontColor := Muted;
  Result.TextSettings.HorzAlign := TTextAlign.Leading;
  Result.TextSettings.VertAlign := TTextAlign.Center;
  Result.HitTest := False;
end;

function TVisualizationForm.AddButton(Parent: TFmxObject; const S: string;
  X,Y,W,H: Single; Handler: TNotifyEvent; Tag: Integer): TRectangle;
var Caption: TText;
begin
  Result := TRectangle.Create(Self);
  Result.Parent := Parent;
  Result.SetBounds(X,Y,W,H);
  Result.Fill.Color := PanelColor;
  Result.Stroke.Kind := TBrushKind.None;
  Result.XRadius := 5;
  Result.YRadius := 5;
  Result.Tag := Tag;
  Result.OnClick := Handler;
  Result.Cursor := crHandPoint;
  Caption := AddText(Result,S,10,0,W-20,H,13);
  Caption.TextSettings.FontColor := TAlphaColors.White;
  Caption.TextSettings.Font.Style := [TFontStyle.fsBold];
end;

function TVisualizationForm.AddEdit(Parent: TFmxObject; const S: string;
  X,Y,W: Single): TEdit;
begin
  Result := TEdit.Create(Self);
  Result.Parent := Parent;
  Result.SetBounds(X,Y,W,32);
  Result.Text := S;
  Result.TextSettings.Font.Family := 'Consolas';
end;

constructor TVisualizationForm.Create(AOwner: TComponent);
var I: Integer; Header: TLayout; Back: TRectangle;
begin
  inherited CreateNew(AOwner);
  Caption := 'PRNG Laboratory - Object Pascal';
  Width := 1360; Height := 900;
  Position := TFormPosition.ScreenCenter;
  Fill.Color := Background;
  FBitmap := TBitmap.Create;
  FTraceLines := TStringList.Create;
  FAlgorithm := 14;
  FZoom := 1; FYaw := 0.6; FPitch := 0.35;

  Back := TRectangle.Create(Self); Back.Parent := Self;
  Back.Align := TAlignLayout.Left; Back.Width := 306;
  Back.Fill.Color := TAlphaColor($FF171A1D); Back.Stroke.Kind := TBrushKind.None;
  FSidebar := TVertScrollBox.Create(Self); FSidebar.Parent := Back;
  FSidebar.Align := TAlignLayout.Client;
  AddText(FSidebar,'PRNG LABORATORY',16,12,272,32,19);
  for I := 0 to 3 do
    FModeButtons[I] := AddButton(FSidebar,ModeNames[I],16+(I mod 2)*138,
      54+(I div 2)*44,130,36,ModeClick,I);
  AddText(FSidebar,'Seed (decimal or $hex)',16,146,270,24);
  FSeed := AddEdit(FSidebar,'123456789',16,172,170);
  AddButton(FSidebar,'Random',194,172,92,32,RandomClick);
  AddText(FSidebar,'Points / samples (1..60000)',16,212,270,24);
  FCount := AddEdit(FSidebar,'30000',16,238,270);
  FParamLabel := AddText(FSidebar,ParameterHelp(FAlgorithm),16,280,270,40);
  FParam := AddEdit(FSidebar,DefaultParameter(FAlgorithm),16,322,270);
  AddButton(FSidebar,'Apply / restart sequence',16,366,270,38,ApplyClick);

  FLCGPanel := TLayout.Create(Self); FLCGPanel.Parent := FSidebar;
  FLCGPanel.SetBounds(16,414,270,282);
  FPreset := TComboBox.Create(Self); FPreset.Parent := FLCGPanel;
  FPreset.SetBounds(0,0,270,32);
  for I := 0 to LCGPresetCount-1 do FPreset.Items.Add(LCGPresets[I].Name);
  FPreset.Items.Add('Custom'); FPreset.ItemIndex := 1;
  AddText(FLCGPanel,'Multiplier a',0,36,270,24); FA := AddEdit(FLCGPanel,'1664525',0,62,270);
  AddText(FLCGPanel,'Increment c',0,98,270,24); FC := AddEdit(FLCGPanel,'1013904223',0,124,270);
  AddText(FLCGPanel,'Modulus m (0 means 2^64)',0,160,270,24); FM := AddEdit(FLCGPanel,'4294967296',0,186,270);
  AddText(FLCGPanel,'Output shift / output bits',0,222,270,24);
  FShift := AddEdit(FLCGPanel,'0',0,248,130); FBits := AddEdit(FLCGPanel,'32',140,248,130);
  FPreset.OnChange := PresetChange;
  for I := 0 to GeneratorCount-1 do
    FAlgoButtons[I] := AddButton(FSidebar,GeneratorTitles[I],16,414+I*42,270,34,AlgoClick,I);

  FMain := TLayout.Create(Self); FMain.Parent := Self; FMain.Align := TAlignLayout.Client;
  Header := TLayout.Create(Self); Header.Parent := FMain; Header.Align := TAlignLayout.Top; Header.Height := 60;
  FTitle := AddText(Header,'',22,8,900,44,22);
  FDescription := AddText(FMain,'',20,0,900,64,14);
  FDescription.Position.Y := 60;
  FDescription.Align := TAlignLayout.Top;
  FDescription.Margins.Left := 20; FDescription.Margins.Right := 20;
  FTools := TLayout.Create(Self); FTools.Parent := FMain; FTools.Align := TAlignLayout.Top; FTools.Height := 48; FTools.Position.Y := 124;
  FStepButton := AddButton(FTools,'Step',20,2,90,34,StepClick,1);
  FTenButton := AddButton(FTools,'Step x10',118,2,110,34,StepClick,10);
  FResetButton := AddButton(FTools,'Reset',236,2,90,34,ResetClick);
  FCodeButton := AddButton(FTools,'Show / hide code',334,2,150,34,CodeClick);
  FSpinButton := AddButton(FTools,'Auto-rotate',20,2,120,34,SpinClick);
  FViewButton := AddButton(FTools,'Reset view',148,2,120,34,ViewClick);
  FPlanesButton := AddButton(FTools,'Find lattice planes',334,2,160,34,PlanesClick);
  FStatus := AddText(FMain,'',16,0,900,58); FStatus.Align := TAlignLayout.Bottom;
  FStatus.Margins.Left := 20; FStatus.Margins.Right := 20;
  FPlot := TPaintBox.Create(Self); FPlot.Parent := FMain; FPlot.Align := TAlignLayout.Client;
  FPlot.OnPaint := PaintPlot; FPlot.OnResize := ResizePlot;
  FPlot.OnMouseDown := MouseDownPlot; FPlot.OnMouseMove := MouseMovePlot;
  FPlot.OnMouseUp := MouseUpPlot; FPlot.OnMouseWheel := MouseWheelPlot;
  FTracePanel := TLayout.Create(Self); FTracePanel.Parent := FMain; FTracePanel.Align := TAlignLayout.Client;
  FCode := TMemo.Create(Self); FCode.Parent := FTracePanel;
  FCode.Align := TAlignLayout.Top; FCode.Height := 210;
  FCode.ReadOnly := True; FCode.WordWrap := False;
  FCode.TextSettings.Font.Family := 'Consolas'; FCode.TextSettings.Font.Size := 13;
  FTrace := TMemo.Create(Self); FTrace.Parent := FTracePanel; FTrace.Align := TAlignLayout.Client;
  FTrace.ReadOnly := True; FTrace.WordWrap := False;
  FTrace.TextSettings.Font.Family := 'Consolas'; FTrace.TextSettings.Font.Size := 14;
  FTrace.Margins.Top := 10;
  FTimer := TTimer.Create(Self); FTimer.Enabled := False; FTimer.Interval := 40; FTimer.OnTimer := Tick;
  System.Randomize;
  FReady := True;
  AlgoClick(FAlgoButtons[FAlgorithm]);
end;

destructor TVisualizationForm.Destroy;
begin
  FTimer.Enabled := False;
  FGenerator.Free;
  FTraceLines.Free;
  FBitmap.Free;
  inherited;
end;

procedure TVisualizationForm.ModeClick(Sender: TObject);
begin
  FMode := TRectangle(Sender).Tag;
  UpdateMode;
end;

procedure TVisualizationForm.UpdateMode;
var I: Integer;
begin
  for I := 0 to 3 do
    if I = FMode then FModeButtons[I].Fill.Color := Accent
    else FModeButtons[I].Fill.Color := PanelColor;
  FTitle.Text := ModeNames[FMode] + '  /  ' + GeneratorTitles[FAlgorithm];
  FPlot.Visible := FMode <> 3; FTracePanel.Visible := FMode = 3;
  FStepButton.Visible := FMode = 3; FTenButton.Visible := FMode = 3;
  FCodeButton.Visible := FMode = 3;
  FSpinButton.Visible := FMode = 2; FViewButton.Visible := FMode = 2;
  FPlanesButton.Visible := FMode = 2;
  if FMode=3 then FResetButton.Position.X := 236
  else if FMode=2 then FResetButton.Position.X := 502
  else FResetButton.Position.X := 20;
  if FMode <> 2 then FTimer.Enabled := False;
  if FMode = 2 then FStatus.Text := 'Consecutive triples. Drag to rotate; mouse wheel to zoom.'
  else if FMode = 0 then FStatus.Text := 'Consecutive pairs (u[2n], u[2n+1]); Apply restarts from the seed.'
  else if FMode = 1 then FStatus.Text := 'Raw output bits: MSB at left, LSB at right. Bottom bars show fraction of 1s; midpoint = 50%.'
  else FStatus.Text := 'Executed Pascal assignments and their resulting values. Step advances one UInt32 output.';
  FDirty := True; FPlot.Repaint;
end;

procedure TVisualizationForm.AlgoClick(Sender: TObject);
var I: Integer; Y: Single;
begin
  FAlgorithm := TRectangle(Sender).Tag;
  FParam.Text := DefaultParameter(FAlgorithm);
  FParamLabel.Text := ParameterHelp(FAlgorithm);
  FLCGPanel.Visible := FAlgorithm = 2;
  Y := 414; if FLCGPanel.Visible then Y := 710;
  for I := 0 to GeneratorCount-1 do
  begin
    FAlgoButtons[I].Position.Y := Y+I*42;
    if I=FAlgorithm then FAlgoButtons[I].Fill.Color := Selected
    else FAlgoButtons[I].Fill.Color := PanelColor;
  end;
  FCode.Text := GeneratorCode(FAlgorithm);
  FDescription.Text := GeneratorDescriptions[FAlgorithm];
  UpdateMode;
  Rebuild;
end;

procedure TVisualizationForm.ApplyClick(Sender: TObject);
begin
  // Editing an LCG field makes the current configuration custom. The selected
  // preset remains a convenient starting point; all displayed fields are used.
  Rebuild;
end;

procedure TVisualizationForm.PresetChange(Sender: TObject);
var P: TLCGParams;
begin
  if (FPreset.ItemIndex < 0) or (FPreset.ItemIndex >= LCGPresetCount) then Exit;
  P := LCGPresets[FPreset.ItemIndex];
  FA.Text := UIntToStr(P.A); FC.Text := UIntToStr(P.C); FM.Text := UIntToStr(P.Modulus);
  FShift.Text := IntToStr(P.Shift); FBits.Text := IntToStr(P.OutBits);
  FParam.Text := IntToStr(FPreset.ItemIndex);
  if FReady then Rebuild;
end;

procedure TVisualizationForm.RandomClick(Sender: TObject);
begin
  // Only seed selection uses the RTL; every plotted value uses Holon.PRNG.
  FSeed.Text := UIntToStr(UInt64(TThread.GetTickCount64) xor (UInt64(System.Random(MaxInt)) shl 32));
  Rebuild;
end;

procedure TVisualizationForm.Rebuild;
var Seed, Param, M: UInt64; I, Count, Shift, Bits: Integer;
    NewGen: TCustomPRNG; NewValues: TArray<UInt32>; Scale: Double;
begin
  if not FReady then Exit;
  FTimer.Enabled := False;
  NewGen := nil;
  M := 0; Shift := 0; Bits := 32;
  try
    Seed := ParseUnsigned(FSeed.Text,'Seed');
    Param := ParseUnsigned(FParam.Text,'Parameter');
    if not TryStrToInt(FCount.Text,Count) or (Count<1) or (Count>60000) then
      raise Exception.Create('Points must be an integer from 1 to 60000.');
    if FAlgorithm=2 then
    begin
      if not TryStrToInt(FShift.Text,Shift) or (Shift<0) or (Shift>63) then
        raise Exception.Create('Output shift must be 0..63.');
      if not TryStrToInt(FBits.Text,Bits) or (Bits<1) or (Bits>32) then
        raise Exception.Create('Output bits must be 1..32.');
      M := ParseUnsigned(FM.Text,'Modulus');
      NewGen := TLinearCongruential.Create(Seed,ParseUnsigned(FA.Text,'Multiplier'),
        ParseUnsigned(FC.Text,'Increment'),M,Shift,Bits);
      Scale := UInt64(1) shl Bits;
      if (M>0) and (M shr Shift < Scale) then
        Scale := (M shr Shift) + UInt64(Ord((M and ((UInt64(1) shl Shift)-1))<>0));
      Scale := Max(1.0,Scale);
    end
    else
    begin
      // Validate before narrowing to constructor-specific integer types.
      if (FAlgorithm=0) and not ((Param=2) or (Param=4) or (Param=6) or (Param=8)) then
        raise Exception.Create('Middle-square digits must be 2, 4, 6 or 8.');
      if (FAlgorithm=4) and ((Param=0) or (Param>High(UInt32))) then
        raise Exception.Create('LFSR polynomial must be 1..$FFFFFFFF.');
      NewGen := NewGenerator(FAlgorithm,Seed,Param);
      Scale := OutputScale(FAlgorithm,Param);
    end;
    SetLength(NewValues,Count*3);
    for I := 0 to High(NewValues) do NewValues[I] := NewGen.Next;
    // Recreate the trace stream at precisely the same initial state.
    NewGen.Free; NewGen := nil;
    if FAlgorithm=2 then
      NewGen := TLinearCongruential.Create(Seed,ParseUnsigned(FA.Text,'Multiplier'),
        ParseUnsigned(FC.Text,'Increment'),M,Shift,Bits)
    else NewGen := NewGenerator(FAlgorithm,Seed,Param);
    FreeAndNil(FGenerator); FGenerator := NewGen; NewGen := nil;
    FValues := NewValues; FScale := Scale; FPoints := Count;
    FIteration := 0; FTrace.Lines.Clear;
    FTrace.Lines.Add('Press Step to execute the first output from seed '+FSeed.Text+'.');
    FTrace.Lines.Add('Arithmetic uses the generator''s unsigned wraparound; values are decimal and hexadecimal.');
    FDirty := True; FPlot.Repaint;
    UpdateMode;
  except
    on E: Exception do
    begin
      // Never let an old stream masquerade as the newly selected algorithm.
      FreeAndNil(FGenerator); FValues := nil; FPoints := 0;
      FTrace.Lines.Clear; FDirty := True; FPlot.Repaint;
      FStatus.Text := 'Invalid settings: '+E.Message;
    end;
  end;
  NewGen.Free;
end;

procedure TVisualizationForm.TraceValue(const Code: string; Value: UInt64);
begin
  Inc(FTraceEvents);
  if FTraceEvents <= 160 then
  begin
    FTraceLines.Add('  '+Code);
    FTraceLines.Add('    => '+UIntToStr(Value)+'    $'+IntToHex(Value,16));
  end;
end;

procedure TVisualizationForm.StepClick(Sender: TObject);
var I, J: Integer; Value: UInt32; Binary: string;
begin
  if FGenerator=nil then Exit;
  FTrace.BeginUpdate;
  try
    if FIteration=0 then FTrace.Lines.Clear;
    for I := 1 to TRectangle(Sender).Tag do
    begin
      FTraceEvents := 0; FTraceLines.Clear;
      FGenerator.OnTrace := TraceValue;
      try Value := FGenerator.Next;
      finally FGenerator.OnTrace := nil; end;
      Inc(FIteration);
      FTrace.Lines.Add('------------------------------------------------------------');
      FTrace.Lines.Add('STEP '+IntToStr(FIteration)+'  |  '+GeneratorNames[FAlgorithm]);
      FTrace.Lines.AddStrings(FTraceLines);
      if FTraceEvents>160 then FTrace.Lines.Add(Format('  ... %d further assignments omitted from display.',[FTraceEvents-160]));
      Binary := '';
      for J := 31 downto 0 do
      begin
        Binary := Binary+Char(Ord('0')+((Value shr J) and 1));
        if (J mod 4=0) and (J<>0) then Binary := Binary+' ';
      end;
      FTrace.Lines.Add('OUTPUT  '+UIntToStr(Value)+'    $'+IntToHex(Value,8));
      FTrace.Lines.Add('BITS    '+Binary);
      FTrace.Lines.Add('u := output / '+FloatToStr(FScale)+' = '+FormatFloat('0.000000000000',Value/FScale));
      FTrace.Lines.Add('');
    end;
    // Bound memory for generators that refill large state arrays.
    while FTrace.Lines.Count>12000 do FTrace.Lines.Delete(0);
  finally FTrace.EndUpdate; end;
  FTrace.GoToTextEnd;
  FStatus.Text := Format('Iteration %d | Live assignment trace | History limited to 12000 lines; 160 assignments per output.',[FIteration]);
end;

procedure TVisualizationForm.ResetClick(Sender: TObject);
begin Rebuild; end;
procedure TVisualizationForm.CodeClick(Sender: TObject);
begin FCode.Visible := not FCode.Visible; end;
procedure TVisualizationForm.SpinClick(Sender: TObject);
begin FTimer.Enabled := not FTimer.Enabled; end;
procedure TVisualizationForm.ViewClick(Sender: TObject);
begin FYaw := 0.6; FPitch := 0.35; FZoom := 1; FDirty := True; FPlot.Repaint; end;
procedure TVisualizationForm.Tick(Sender: TObject);
begin FYaw := FYaw+0.025; FDirty := True; FPlot.Repaint; end;
procedure TVisualizationForm.ResizePlot(Sender: TObject);
begin FDirty := True; end;

function TVisualizationForm.Project(X,Y,Z: Double): TPointF;
var X1,Z1,Y1,Z2,K: Double;
begin
  X := X-0.5; Y := Y-0.5; Z := Z-0.5;
  X1 := X*Cos(FYaw)-Z*Sin(FYaw); Z1 := X*Sin(FYaw)+Z*Cos(FYaw);
  Y1 := Y*Cos(FPitch)-Z1*Sin(FPitch); Z2 := Y*Sin(FPitch)+Z1*Cos(FPitch);
  K := 2.2/(3.2+Z2)*Min(FBitmap.Width,FBitmap.Height)*0.9*FZoom;
  Result := PointF(FBitmap.Width/2+X1*K,FBitmap.Height/2-Y1*K);
end;

procedure TVisualizationForm.Render;
var Data: TBitmapData; W,H,I,J,X,Y,Rows,BitCount,L,R,T,B: Integer;
    Ones: array[0..31] of Integer; P: TPointF;
    U,V,Fraction: Double; C: TAlphaColor; Corners: array[0..7] of TPointF;
    procedure Pixel(PX,PY: Integer; Color: TAlphaColor);
    begin if (PX>=0) and (PX<W) and (PY>=0) and (PY<H) then Data.SetPixel(PX,PY,Color); end;
    procedure Text(const S: string; X,Y,W,H: Single);
    begin FBitmap.Canvas.FillText(RectF(X,Y,X+W,Y+H),S,False,1,[],TTextAlign.Leading,TTextAlign.Center); end;
begin
  W := Max(1,Round(FPlot.Width)); H := Max(1,Round(FPlot.Height));
  FBitmap.SetSize(W,H); FBitmap.Clear(Background);
  if (FPoints=0) or (W<100) or (H<100) then Exit;
  BitCount := EnsureRange(Ceil(Log2(FScale)),1,32);
  Rows := Min(FPoints,Max(1,(H-100) div 3));
  FillChar(Ones,SizeOf(Ones),0);
  if FBitmap.Map(TMapAccess.ReadWrite,Data) then
  try
    case FMode of
      0: for I := 0 to FPoints-1 do
        begin
          X := 42+Trunc(FValues[2*I]/FScale*(W-64));
          Y := H-36-Trunc(FValues[2*I+1]/FScale*(H-60));
          Pixel(X,Y,Accent);
        end;
      1: for I := 0 to Rows-1 do
        for J := 0 to BitCount-1 do
        begin
          if ((FValues[I] shr J) and 1)<>0 then
          begin C := Accent; Inc(Ones[J]); end
          else C := TAlphaColor($FF252D32);
          L := 20+Trunc((BitCount-1-J)*(W-40)/BitCount);
          R := 20+Trunc((BitCount-J)*(W-40)/BitCount)-2;
          T := 32+Trunc(I*(H-100)/Rows); B := 32+Trunc((I+1)*(H-100)/Rows)-1;
          for Y := T to B do for X := L to R do Pixel(X,Y,C);
        end;
      2: for I := 0 to FPoints-1 do
        begin
          P := Project(FValues[3*I]/FScale,FValues[3*I+1]/FScale,FValues[3*I+2]/FScale);
          X := Round(P.X); Y := Round(P.Y);
          Pixel(X,Y,Accent);
          if FPoints<20000 then Pixel(X+1,Y,Accent);
        end;
    end;
  finally FBitmap.Unmap(Data); end;
  if FBitmap.Canvas.BeginScene then
  try
    FBitmap.Canvas.Stroke.Color := TAlphaColor($FF46535B);
    FBitmap.Canvas.Stroke.Thickness := 1;
    FBitmap.Canvas.Fill.Color := Muted;
    FBitmap.Canvas.Font.Size := 12;
    case FMode of
      0: begin
        FBitmap.Canvas.DrawRect(RectF(41,23,W-21,H-35),0,0,[],1);
        Text('1',22,16,20,20); Text('0',22,H-42,20,20);
        Text('0',40,H-30,20,20); Text('1',W-30,H-30,20,20);
        Text('u[2n]',W/2,H-28,100,20);
      end;
      1: begin
        for J := 0 to BitCount-1 do
        begin
          U := 20+(BitCount-1-J)*(W-40)/BitCount;
          V := (W-40)/BitCount-2;
          Text(IntToStr(J),U,4,V,22);
          Fraction := Ones[J]/Rows;
          FBitmap.Canvas.Fill.Color := Accent;
          FBitmap.Canvas.FillRect(RectF(U,H-48-28*Fraction,U+V,H-48),0,0,[],1);
          FBitmap.Canvas.Fill.Color := Muted;
          if V>=28 then Text(IntToStr(Round(Fraction*100))+'%',U,H-40,V,22);
        end;
        FBitmap.Canvas.DrawLine(PointF(20,H-62),PointF(W-20,H-62),1);
        Text(Format('%d sequential outputs displayed',[Rows]),20,H-20,400,20);
      end;
      2: begin
        for I := 0 to 7 do Corners[I] := Project(I and 1,(I shr 1) and 1,(I shr 2) and 1);
        for I := 0 to 7 do for J := 0 to 2 do
          if (I and (1 shl J))=0 then FBitmap.Canvas.DrawLine(Corners[I],Corners[I or (1 shl J)],1);
        Text('u[n]',Corners[1].X,Corners[1].Y,70,20);
        Text('u[n+1]',Corners[2].X,Corners[2].Y,70,20);
        Text('u[n+2]',Corners[4].X,Corners[4].Y,70,20);
      end;
    end;
  finally FBitmap.Canvas.EndScene; end;
end;

procedure TVisualizationForm.PaintPlot(Sender: TObject; Canvas: TCanvas);
begin
  if FDirty then begin Render; FDirty := False; end;
  Canvas.DrawBitmap(FBitmap,RectF(0,0,FBitmap.Width,FBitmap.Height),FPlot.LocalRect,1,True);
end;

procedure TVisualizationForm.MouseDownPlot(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X,Y: Single);
begin
  FDragging := (FMode=2) and (Button=TMouseButton.mbLeft);
  FLastMouse := PointF(X,Y);
end;
procedure TVisualizationForm.MouseMovePlot(Sender: TObject; Shift: TShiftState; X,Y: Single);
begin
  if FDragging and (ssLeft in Shift) then
  begin
    FYaw := FYaw+(X-FLastMouse.X)*0.01;
    FPitch := EnsureRange(FPitch+(Y-FLastMouse.Y)*0.01,-1.55,1.55);
    FLastMouse := PointF(X,Y); FDirty := True; FPlot.Repaint;
  end;
end;
procedure TVisualizationForm.MouseUpPlot(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X,Y: Single);
begin FDragging := False; end;
procedure TVisualizationForm.MouseWheelPlot(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; var Handled: Boolean);
begin
  if FMode<>2 then Exit;
  FZoom := EnsureRange(FZoom*Power(1.001,WheelDelta),0.3,3.5);
  Handled := True; FDirty := True; FPlot.Repaint;
end;

procedure TVisualizationForm.PlanesClick(Sender: TObject);
var A,B,C,I,J,N,Bin,Occupied,Best,A0,B0,C0: Integer;
    Hist: array[0..255] of Boolean; Lo,Span,D: Double;
begin
  if FPoints<32 then begin FStatus.Text := 'Use at least 32 points for plane search.'; Exit; end;
  FTimer.Enabled := False;
  N := Min(FPoints,4000); Best := 257; A0 := 0; B0 := 0; C0 := 0;
  for A := -4 to 4 do for B := -4 to 4 do for C := -4 to 4 do
  begin
    if (A=0) and (B=0) and (C=0) then Continue;
    FillChar(Hist,SizeOf(Hist),0);
    Lo := Min(0,A)+Min(0,B)+Min(0,C); Span := Abs(A)+Abs(B)+Abs(C);
    for I := 0 to N-1 do
    begin
      D := (A*Double(FValues[3*I])+B*Double(FValues[3*I+1])+C*Double(FValues[3*I+2]))/FScale;
      Bin := EnsureRange(Trunc((D-Lo)/Span*256),0,255); Hist[Bin] := True;
    end;
    Occupied := 0;
    for J := 0 to 255 do if Hist[J] then Inc(Occupied);
    if Occupied<Best then begin Best:=Occupied; A0:=A; B0:=B; C0:=C; end;
  end;
  // Align the camera with the plane normal so the planes can be seen edge-on.
  FYaw := ArcTan2(-C0,A0);
  FPitch := 0;
  FDirty := True; FPlot.Repaint;
  FStatus.Text := Format('Heuristic normal (%d, %d, %d): %d/256 occupied projection bins (%d points). This is not a statistical test.',[A0,B0,C0,Best,N]);
end;

procedure TVisualizationForm.RunSmokeTests(const LogFile: string);
var Log: TStringList; I,J: Integer; Stage: string;
begin
  Log := TStringList.Create;
  Stage := 'start';
  try
    try
      FCount.Text := '512';
      for I := 0 to GeneratorCount-1 do
      begin
        Stage := GeneratorNames[I]+': select';
        AlgoClick(FAlgoButtons[I]);
        if FGenerator=nil then raise Exception.Create(FStatus.Text);
        for J := 0 to 2 do
        begin
          Stage := GeneratorNames[I]+': render '+IntToStr(J);
          ModeClick(FModeButtons[J]);
          Render;
          if FBitmap.IsEmpty then raise Exception.Create('Empty plot bitmap');
        end;
        Stage := GeneratorNames[I]+': step trace';
        ModeClick(FModeButtons[3]);
        StepClick(FTenButton);
        if FIteration<>10 then raise Exception.Create('Step x10 failed');
        if Pos('OUTPUT',FTrace.Text)=0 then raise Exception.Create('Trace output missing');
        ResetClick(nil);
        if FIteration<>0 then raise Exception.Create('Reset failed');
        Log.Add(GeneratorNames[I]+': three render modes, trace x10 and reset passed');
      end;
      AlgoClick(FAlgoButtons[2]);
      for I := 0 to LCGPresetCount-1 do
      begin
        FPreset.ItemIndex := I;
        PresetChange(nil);
        if FGenerator=nil then raise Exception.Create(FStatus.Text);
      end;
      ModeClick(FModeButtons[2]);
      PlanesClick(nil);
      if Pos('Heuristic normal',FStatus.Text)=0 then raise Exception.Create('Plane search failed');
      FSeed.Text := '-1'; Rebuild;
      if FGenerator<>nil then raise Exception.Create('Negative seed was accepted');
      FSeed.Text := '18446744073709551615'; Rebuild;
      if FGenerator=nil then raise Exception.Create('UInt64 max seed was rejected');
      FCount.Text := '0'; Rebuild;
      if FGenerator<>nil then raise Exception.Create('Zero point count was accepted');
      Log.Add('PASS: LCG presets, plane search, UInt64 seed, invalid settings');
    except
      on E: Exception do
      begin
        Log.Add('FAIL at '+Stage+': '+E.ClassName+': '+E.Message);
        Log.SaveToFile(LogFile);
        raise;
      end;
    end;
    Log.SaveToFile(LogFile);
  finally Log.Free; end;
end;

end.
