unit DBConnectionManagerUnit;

interface

uses
  System.Classes, Data.Win.ADODB, Data.DB, System.SysUtils;

type
  TDatabaseType = (dtAccess, dtSQLite, dtSQLServer);

  TDBConnectionManager = class
  private
    FConnection: TADOConnection;
    FConnected: Boolean;
    FLastError: string;
    FDatabaseName: string;
    function GetConnected: Boolean;
    function GetDatabaseName: string;
  public
    constructor Create;
    destructor Destroy; override;
    
    function Connect(const AConnectionString: string; ADbType: TDatabaseType): Boolean;
    function TestConnection(const AConnectionString: string; ADbType: TDatabaseType): Boolean;
    procedure Disconnect;
    
    property Connected: Boolean read GetConnected;
    property LastError: string read FLastError;
    property DatabaseName: string read GetDatabaseName;
  end;

implementation

{ TDBConnectionManager }

constructor TDBConnectionManager.Create;
begin
  inherited;
  FConnection := TADOConnection.Create(nil);
  FConnected := False;
  FLastError := '';
  FDatabaseName := '';
end;

destructor TDBConnectionManager.Destroy;
begin
  Disconnect;
  FConnection.Free;
  inherited;
end;

function TDBConnectionManager.Connect(const AConnectionString: string; ADbType: TDatabaseType): Boolean;
begin
  Result := False;
  try
    FConnection.Close;
    FConnection.ConnectionString := AConnectionString;
    FConnection.LoginPrompt := False;
    FConnection.Open;
    
    FConnected := True;
    FLastError := '';
    
    // 设置数据库名称
    case ADbType of
      dtAccess: FDatabaseName := 'Access: ' + ExtractFileName(AConnectionString);
      dtSQLite: FDatabaseName := 'SQLite: ' + ExtractFileName(AConnectionString);
      dtSQLServer: FDatabaseName := 'SQL Server: ' + Copy(AConnectionString, 1, Pos(';', AConnectionString)-1);
    end;
    
    Result := True;
  except
    on E: Exception do
    begin
      FConnected := False;
      FLastError := E.Message;
      Result := False;
    end;
  end;
end;

function TDBConnectionManager.TestConnection(const AConnectionString: string; ADbType: TDatabaseType): Boolean;
var
  TestConnection: TADOConnection;
begin
  Result := False;
  TestConnection := TADOConnection.Create(nil);
  try
    try
      TestConnection.ConnectionString := AConnectionString;
      TestConnection.LoginPrompt := False;
      TestConnection.Open;
      Result := True;
      FLastError := '';
    except
      on E: Exception do
      begin
        FLastError := E.Message;
        Result := False;
      end;
    end;
  finally
    if not TestConnection.Connected then
      TestConnection.Free;
  end;
end;

procedure TDBConnectionManager.Disconnect;
begin
  if FConnection.Connected then
    FConnection.Close;
  FConnected := False;
  FDatabaseName := '';
end;

function TDBConnectionManager.GetConnected: Boolean;
begin
  Result := FConnected and FConnection.Connected;
end;

function TDBConnectionManager.GetDatabaseName: string;
begin
  Result := FDatabaseName;
end;

end.