unit MainUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, 
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ComCtrls, Vcl.ToolWin, Vcl.ActnList, Vcl.ActnMan, Data.DB,
  Vcl.Grids, Vcl.DBGrids, Vcl.Menus, Vcl.StdCtrls, Vcl.ExtCtrls,
  DBConnectionManagerUnit, SchemaExtractorUnit, DataModuleUnit;

type
  TMainForm = class(TForm)
    ActionManager1: TActionManager;
    ActionToolBar1: TActionToolBar;
    actConnect: TAction;
    StatusBar1: TStatusBar;
    Splitter1: TSplitter;
    PanelLeft: TPanel;
    PanelRight: TPanel;
    TreeViewSchema: TTreeView;
    DBGridTables: TDBGrid;
    DataSourceTables: TDataSource;
    procedure FormCreate(Sender: TObject);
    procedure actConnectExecute(Sender: TObject);
    procedure TreeViewSchemaClick(Sender: TObject);
  private
    FDBConnectionManager: TDBConnectionManager;
    FSchemaExtractor: TSchemaExtractor;
    procedure LoadSchemaToTree;
    procedure LoadTableFields(const ATableName: string);
    procedure UpdateStatusBar;
  public
    destructor Destroy; override;
  end;

var
  MainForm: TMainForm;

implementation

uses
  ConfigFormUnit;

{$R *.dfm}

procedure TMainForm.FormCreate(Sender: TObject);
begin
  FDBConnectionManager := TDBConnectionManager.Create;
  FSchemaExtractor := TSchemaExtractor.Create(FDBConnectionManager);
  UpdateStatusBar;
end;

destructor TMainForm.Destroy;
begin
  FSchemaExtractor.Free;
  FDBConnectionManager.Free;
  inherited;
end;

procedure TMainForm.actConnectExecute(Sender: TObject);
begin
  if ConfigForm.ShowModal = mrOk then
  begin
    // 连接成功后加载模式信息
    LoadSchemaToTree;
    UpdateStatusBar;
  end;
end;

procedure TMainForm.LoadSchemaToTree;
var
  Tables, Views: TStringList;
  i: Integer;
  TableNode, ViewNode, FieldNode: TTreeNode;
  Fields: TStringList;
  j: Integer;
begin
  if not FDBConnectionManager.Connected then
    Exit;

  TreeViewSchema.Items.Clear;

  // 获取表和视图列表
  Tables := TStringList.Create;
  Views := TStringList.Create;
  try
    FSchemaExtractor.GetTables(Tables);
    FSchemaExtractor.GetViews(Views);

    // 添加表节点
    if Tables.Count > 0 then
    begin
      TableNode := TreeViewSchema.Items.Add(nil, 'Tables');
      for i := 0 to Tables.Count - 1 do
      begin
        FieldNode := TreeViewSchema.Items.AddChild(TableNode, Tables[i]);
        FieldNode.ImageIndex := 1;
        FieldNode.SelectedIndex := 1;
      end;
    end;

    // 添加视图节点
    if Views.Count > 0 then
    begin
      ViewNode := TreeViewSchema.Items.Add(nil, 'Views');
      for i := 0 to Views.Count - 1 do
      begin
        FieldNode := TreeViewSchema.Items.AddChild(ViewNode, Views[i]);
        FieldNode.ImageIndex := 2;
        FieldNode.SelectedIndex := 2;
      end;
    end;
  finally
    Tables.Free;
    Views.Free;
  end;
end;

procedure TMainForm.TreeViewSchemaClick(Sender: TObject);
var
  SelectedNode: TTreeNode;
  NodeType: string;
begin
  SelectedNode := TreeViewSchema.Selected;
  if Assigned(SelectedNode) and Assigned(SelectedNode.Parent) then
  begin
    NodeType := SelectedNode.Parent.Text;
    if (NodeType = 'Tables') or (NodeType = 'Views') then
    begin
      LoadTableFields(SelectedNode.Text);
    end;
  end;
end;

procedure TMainForm.LoadTableFields(const ATableName: string);
var
  Fields: TStringList;
  i: Integer;
  FieldInfo: TFieldInfo;
begin
  if not FDBConnectionManager.Connected then
    Exit;

  Fields := TStringList.Create;
  try
    FSchemaExtractor.GetTableFields(ATableName, Fields);

    // 清除现有数据
    DataModule1.FieldQuery.Close;
    DataModule1.FieldQuery.SQL.Clear;
    DataModule1.FieldQuery.SQL.Add('DELETE FROM FieldInfo WHERE TableName = :TableName');
    DataModule1.FieldQuery.ParamByName('TableName').AsString := ATableName;
    DataModule1.FieldQuery.ExecSQL;
    
    // 插入新的字段信息
    for i := 0 to Fields.Count - 1 do
    begin
      FieldInfo := TFieldInfo(Fields.Objects[i]);
      try
        DataModule1.FieldQuery.Close;
        DataModule1.FieldQuery.SQL.Clear;
        DataModule1.FieldQuery.SQL.Add('INSERT INTO FieldInfo (TableName, FieldName, FieldType, FieldSize, IsNullable)');
        DataModule1.FieldQuery.SQL.Add('VALUES (:TableName, :FieldName, :FieldType, :FieldSize, :IsNullable)');
        DataModule1.FieldQuery.ParamByName('TableName').AsString := ATableName;
        DataModule1.FieldQuery.ParamByName('FieldName').AsString := FieldInfo.Name;
        DataModule1.FieldQuery.ParamByName('FieldType').AsString := FieldInfo.DataType;
        DataModule1.FieldQuery.ParamByName('FieldSize').AsInteger := FieldInfo.Size;
        DataModule1.FieldQuery.ParamByName('IsNullable').AsString := IfThen(FieldInfo.IsNullable, 'Y', 'N');
        DataModule1.FieldQuery.ExecSQL;
      finally
        FieldInfo.Free;
      end;
    end;

    // 显示表的字段信息
    DataModule1.FieldQuery.Close;
    DataModule1.FieldQuery.SQL.Clear;
    DataModule1.FieldQuery.SQL.Add('SELECT * FROM FieldInfo WHERE TableName = :TableName ORDER BY FieldName');
    DataModule1.FieldQuery.ParamByName('TableName').AsString := ATableName;
    DataModule1.FieldQuery.Open;
  except
    on E: Exception do
      ShowMessage('Error loading table fields: ' + E.Message);
  end;
  Fields.Free;
end;

procedure TMainForm.UpdateStatusBar;
begin
  if FDBConnectionManager.Connected then
    StatusBar1.Panels[0].Text := 'Connected to: ' + FDBConnectionManager.DatabaseName
  else
    StatusBar1.Panels[0].Text := 'Not connected';
end;

end.