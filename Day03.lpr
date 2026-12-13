program Day03;

{$mode delphi}{$H+}
{$modeswitch advancedrecords}

uses
    Classes, SysUtils, Generics.Collections, streamex, bufstream;

type
    TPlant = record
        X: integer;
        Y: integer;

        constructor Init(AX, AY: integer);
    end;

(**********************************)
(*         TPlant methods         *)
(**********************************)

constructor TPlant.Init(AX, AY: integer); begin
    X := AX;
    Y := AY;
end;

(*************************************)
(*         Regular functions         *)
(*************************************)

function HasTree(constref AForest: TList<TPlant>; ATree: TPlant): boolean;
var
    I: integer;
begin
    for I := 0 to AForest.Count-1 do
        if (AForest[I].X = ATree.X) and (AForest[I].Y = ATree.Y) then
            Exit(true);

    Result := false;
end;

function CheckSquare(
    constref AForest: TList<TPlant>;
    AFirst: integer;
    ASecond: integer
): boolean;
var
    FirstPlant: TPlant;
    SecondPlant: TPlant;
    DiffX: integer;
    DiffY: integer;
    ThirdPlant: TPlant;
    FourthPlant: TPlant;
begin
    FirstPlant := AForest[AFirst];
    SecondPlant := AForest[ASecond];

    { Use the first two points to find the third and fourth }
    DiffX := SecondPlant.X - FirstPlant.X;
    DiffY := SecondPlant.Y - FirstPlant.Y;

    { Guaranteed to result in a square }
    ThirdPlant := TPlant.Init(
        FirstPlant.X - DiffY,
        FirstPlant.Y + DiffX
    );
    FourthPlant := TPlant.Init(
        SecondPlant.X - DiffY,
        SecondPlant.Y + DiffX
    );

    { Check if the two hypothetical points exist }
    Result := (HasTree(AForest, ThirdPlant) and HasTree(AForest, FourthPlant));
end;

{ Trees are GUARANTEED to be in order top->down, and left->right }
function LoadForest(AFileName: String): TList<TPlant>;
var
    Stream: TFileStream;
    BufSt: TReadBufStream;
    Reader: TStreamReader;
    Line: String;
    X, Y: integer;
begin
    Result := TList<TPlant>.Create;

    try
        Stream := TFileStream.Create(AFileName, fmOpenRead);
        try
            BufSt := TReadBufStream.Create(Stream);
            try
                Reader := TStreamReader.Create(BufSt);
                try
                    Y := 0;
                    while not Reader.Eof do
                    begin
                        Line := Reader.ReadLine;
                        for X := 0 to Line.Length-1 do
                            if Line[X+1] = '#' then
                                Result.Add(TPlant.Init(X, Y));
                        Y := Y+1;
                    end;
                finally
                    Reader.Free;
                end;
            finally
                BufSt.Free;
            end;
        finally
            Stream.Free;
        end;
    except
        on E: Exception do
        begin
            FreeAndNil(Result);
            raise;
        end;
    end;
end;

function CountSquaresPartOne(constref AForest: TList<TPlant>): integer;
var
    I, J: integer;
begin
    Result := 0;
    for I := 0 to AForest.Count-1 do
        for J := I+1 to AForest.Count-1 do
            { The condition here is the 2nd point has to be on the same Y }
            { level as the 1st point. }
            if (AForest[J].Y = AForest[I].Y) and CheckSquare(AForest, I, J) then
                Result := Result + 1;
end;

function CountSquaresPartTwo(constref AForest: TList<TPlant>): integer;
var
    I, J: integer;
begin
    Result := 0;
    for I := 0 to AForest.Count-1 do
        for J := I+1 to AForest.Count-1 do
            { The condition here is that the 2nd point just has to be }
            { at a greater X than the 1st point. }
            { That keeps duplicate squares from getting tested. }
            if (AForest[J].X > AForest[I].X) and CheckSquare(AForest, I, J) then
                Result := Result + 1;
end;

var
    Trees: TList<TPlant>;
begin
    Trees := LoadForest('advent03input.txt');
    WriteLn('Part one: ', CountSquaresPartOne(Trees));
    WriteLn('Part two: ', CountSquaresPartTwo(Trees));
    Trees.Free;
end.
