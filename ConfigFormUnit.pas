unit ConfigFormUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, 
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.Buttons, DBConnectionManagerUnit;

type
  TConfigForm = class(TForm)
    PageControl1: TPageControl;
    tabAccess: TTabSheet;
    tabSQLite: TTabSheet;
    tabSQLServer: TTabSheet;
    GroupBoxAccess: TGroupBox;
    Label1: TLabel;
    edtAccessPath: TEdit;
    btnBrowseAccess: TButton;
    btnTestAccess: TButton;
    GroupBoxSQLite: TGroupBox;
    Label2: TLabel;
    edtSQLitePath: TEdit;
    btnBrowseSQLite: TButton;
    btnTestSQLite: TButton;
    GroupBoxSQLServer: TGroupBox;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    edtServer: TEdit;
    edtDatabase: TEdit;
    edtUsername: TEdit;
    edtPassword: TEdit;
    Label6: TLabel;
    btnTestSQLServer: TButton;
    btnOK: TButton;
    btnCancel: TButton;
    dlgOpen: TOpenDialog;
    lblStatus: TLabel;
    procedure btnBrowseAccessClick(Sender: TObject);
    procedure btnBrowseSQLiteClick(Sender: TObject);
    procedure btnTestAccessClick(Sender: TObject);
    procedure btnTestSQLiteClick(Sender: TObject);
    procedure btnTestSQLServerClick(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FDBConnectionManager: TDBConnectionManager;
    procedure UpdateConnectionStatus(const Status: string; Success: Boolean = True);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  ConfigForm: TConfigForm;

implementation

{$R *.dfm}

constructor TConfigForm.Create(AOwner: TComponent);
begin
  inherited;
  FDBConnectionManager := TDBConnectionManager.Create;
end;

destructor TConfigForm.Destroy;
begin
  FDBConnectionManager.Free;
  inherited;
end;

procedure TConfigForm.FormCreate(Sender: TObject);
begin
  dlgOpen.Filter := 'Database Files (*.mdb;*.accdb)|*.mdb;*.accdb|All Files (*.*)|*.*';
  UpdateConnectionStatus('No connection established', False);
end;

procedure TConfigForm.btnBrowseAccessClick(Sender: TObject);
begin
  dlgOpen.Filter := 'Access Database Files (*.mdb;*.accdb)|*.mdb;*.accdb|All Files (*.*)|*.*';
  if dlgOpen.Execute then
    edtAccessPath.Text := dlgOpen.FileName;
end;

procedure TConfigForm.btnBrowseSQLiteClick(Sender: TObject);
begin
  dlgOpen.Filter := 'SQLite Database Files (*.db;*.sqlite;*.sqlite3)|*.db;*.sqlite;*.sqlite3|All Files (*.*)|*.*';
  if dlgOpen.Execute then
    edtSQLitePath.Text := dlgOpen.FileName;
end;

procedure TConfigForm.btnTestAccessClick(Sender: TObject);
var
  ConnectionString: string;
begin
  if edtAccessPath.Text = '' then
  begin
    UpdateConnectionStatus('Please select an Access database file', False);
    Exit;
  end;

  ConnectionString := Format('Provider=Microsoft.ACE.OLEDB.12.0;Data Source=%s;Persist Security Info=False;', [edtAccessPath.Text]);
  
  if FDBConnectionManager.TestConnection(ConnectionString, dtAccess) then
    UpdateConnectionStatus('Access connection successful', True)
  else
    UpdateConnectionStatus('Access connection failed: ' + FDBConnectionManager.LastError, False);
end;

procedure TConfigForm.btnTestSQLiteClick(Sender: TObject);
var
  ConnectionString: string;
begin
  if edtSQLitePath.Text = '' then
  begin
    UpdateConnectionStatus('Please select a SQLite database file', False);
    Exit;
  end;

  ConnectionString := Format('Driver={SQLite3 ODBC Driver};Database=%s;StepAPI=N;', [edtSQLitePath.Text]);
  
  if FDBConnectionManager.TestConnection(ConnectionString, dtSQLite) then
    UpdateConnectionStatus('SQLite connection successful', True)
  else
    UpdateConnectionStatus('SQLite connection failed: ' + FDBConnectionManager.LastError, False);
end;

procedure TConfigForm.btnTestSQLServerClick(Sender: TObject);
var
  ConnectionString: string;
begin
  if (edtServer.Text = '') or (edtDatabase.Text = '') then
  begin
    UpdateConnectionStatus('Please fill in Server and Database fields', False);
    Exit;
  end;

  if (edtUsername.Text <> '') and (edtPassword.Text <> '') then
    ConnectionString := Format('Provider=SQLOLEDB;Data Source=%s;Initial Catalog=%s;User ID=%s;Password=%s;Persist Security Info=True;',
      [edtServer.Text, edtDatabase.Text, edtUsername.Text, edtPassword.Text])
  else
    ConnectionString := Format('Provider=SQLOLEDB;Data Source=%s;Initial Catalog=%s;Integrated Security=SSPI;',
      [edtServer.Text, edtDatabase.Text]);

  if FDBConnectionManager.TestConnection(ConnectionString, dtSQLServer) then
    UpdateConnectionStatus('SQL Server connection successful', True)
  else
    UpdateConnectionStatus('SQL Server connection failed: ' + FDBConnectionManager.LastError, False);
end;

procedure TConfigForm.btnOKClick(Sender: TObject);
var
  ConnectionString: string;
  DbType: TDatabaseType;
begin
  case PageControl1.ActivePageIndex of
    0: // Access tab
      begin
        if edtAccessPath.Text = '' then
        begin
          ShowMessage('Please select an Access database file');
          ModalResult := mrNone;
          Exit;
        end;
        ConnectionString := Format('Provider=Microsoft.ACE.OLEDB.12.0;Data Source=%s;Persist Security Info=False;', [edtAccessPath.Text]);
        DbType := dtAccess;
      end;
    1: // SQLite tab
      begin
        if edtSQLitePath.Text = '' then
        begin
          ShowMessage('Please select a SQLite database file');
          ModalResult := mrNone;
          Exit;
        end;
        ConnectionString := Format('Driver={SQLite3 ODBC Driver};Database=%s;StepAPI=N;', [edtSQLitePath.Text]);
        DbType := dtSQLite;
      end;
    2: // SQL Server tab
      begin
        if (edtServer.Text = '') or (edtDatabase.Text = '') then
        begin
          ShowMessage('Please fill in Server and Database fields');
          ModalResult := mrNone;
          Exit;
        end;
        
        if (edtUsername.Text <> '') and (edtPassword.Text <> '') then
          ConnectionString := Format('Provider=SQLOLEDB;Data Source=%s;Initial Catalog=%s;User ID=%s;Password=%s;Persist Security Info=True;',
            [edtServer.Text, edtDatabase.Text, edtUsername.Text, edtPassword.Text])
        else
          ConnectionString := Format('Provider=SQLOLEDB;Data Source=%s;Initial Catalog=%s;Integrated Security=SSPI;',
            [edtServer.Text, edtDatabase.Text]);
        DbType := dtSQLServer;
      end;
    else
      begin
        ShowMessage('Please select a valid database type');
        ModalResult := mrNone;
        Exit;
      end;
  end;

  if FDBConnectionManager.Connect(ConnectionString, DbType) then
  begin
    UpdateConnectionStatus('Connection established successfully', True);
    ModalResult := mrOk;
  end
  else
  begin
    UpdateConnectionStatus('Connection failed: ' + FDBConnectionManager.LastError, False);
    ModalResult := mrNone;
  end;
end;

procedure TConfigForm.UpdateConnectionStatus(const Status: string; Success: Boolean);
begin
  lblStatus.Caption := Status;
  if Success then
    lblStatus.Font.Color := clGreen
  else
    lblStatus.Font.Color := clRed;
end;

end.