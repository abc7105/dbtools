unit SchemaExtractorUnit;

interface

uses
  System.Classes, DBConnectionManagerUnit, System.SysUtils;

type
  TFieldInfo = class
  public
    Name: string;
    DataType: string;
    Size: Integer;
    IsNullable: Boolean;
    constructor Create(AName, ADataType: string; ASize: Integer; AIsNullable: Boolean);
  end;

  TSchemaExtractor = class
  private
    FDBConnectionManager: TDBConnectionManager;
  public
    constructor Create(ADBConnectionManager: TDBConnectionManager);
    
    procedure GetTables(ATables: TStrings);
    procedure GetViews(AViews: TStrings);
    procedure GetTableFields(const ATableName: string; AFields: TStrings);
  end;

implementation

constructor TFieldInfo.Create(AName, ADataType: string; ASize: Integer; AIsNullable: Boolean);
begin
  inherited Create;
  Name := AName;
  DataType := ADataType;
  Size := ASize;
  IsNullable := AIsNullable;
end;

constructor TSchemaExtractor.Create(ADBConnectionManager: TDBConnectionManager);
begin
  inherited Create;
  FDBConnectionManager := ADBConnectionManager;
end;

procedure TSchemaExtractor.GetTables(ATables: TStrings);
var
  Query: TADOQuery;
begin
  if not FDBConnectionManager.Connected then
    Exit;

  Query := TADOQuery.Create(nil);
  try
    Query.Connection := FDBConnectionManager.FConnection;
    
    // 根据不同数据库类型使用不同的查询语句
    case Pos('Microsoft.ACE.OLEDB', FDBConnectionManager.FConnection.ConnectionString) of
      0: // 非Access数据库
        begin
          if Pos('SQL Server', FDBConnectionManager.DatabaseName) > 0 then
          begin
            // SQL Server
            Query.SQL.Text := 'SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = ''BASE TABLE'' ORDER BY TABLE_NAME';
          end
          else
          begin
            // SQLite或其他
            Query.SQL.Text := 'SELECT name FROM sqlite_master WHERE type = ''table'' AND name NOT LIKE ''sqlite_%'' ORDER BY name';
          end;
        end;
      else // Access数据库
        begin
          Query.SQL.Text := 'SELECT Name FROM MSysObjects WHERE Type=1 AND Flags=0 ORDER BY Name';
        end;
    end;
    
    Query.Open;
    ATables.Clear;
    while not Query.Eof do
    begin
      ATables.Add(Query.Fields[0].AsString);
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

procedure TSchemaExtractor.GetViews(AViews: TStrings);
var
  Query: TADOQuery;
begin
  if not FDBConnectionManager.Connected then
    Exit;

  Query := TADOQuery.Create(nil);
  try
    Query.Connection := FDBConnectionManager.FConnection;
    
    // 根据不同数据库类型使用不同的查询语句
    case Pos('Microsoft.ACE.OLEDB', FDBConnectionManager.FConnection.ConnectionString) of
      0: // 非Access数据库
        begin
          if Pos('SQL Server', FDBConnectionManager.DatabaseName) > 0 then
          begin
            // SQL Server
            Query.SQL.Text := 'SELECT TABLE_NAME FROM INFORMATION_SCHEMA.VIEWS ORDER BY TABLE_NAME';
          end
          else
          begin
            // SQLite或其他
            Query.SQL.Text := 'SELECT name FROM sqlite_master WHERE type = ''view'' ORDER BY name';
          end;
        end;
      else // Access数据库
        begin
          Query.SQL.Text := 'SELECT Name FROM MSysObjects WHERE Type=5 AND Flags=0 ORDER BY Name';
        end;
    end;
    
    Query.Open;
    AViews.Clear;
    while not Query.Eof do
    begin
      AViews.Add(Query.Fields[0].AsString);
      Query.Next;
    end;
  finally
    Query.Free;
  end;
end;

procedure TSchemaExtractor.GetTableFields(const ATableName: string; AFields: TStrings);
var
  Query: TADOQuery;
  FieldInfo: TFieldInfo;
begin
  if not FDBConnectionManager.Connected then
    Exit;

  Query := TADOQuery.Create(nil);
  try
    Query.Connection := FDBConnectionManager.FConnection;
    
    // 根据不同数据库类型使用不同的查询语句来获取字段信息
    case Pos('Microsoft.ACE.OLEDB', FDBConnectionManager.FConnection.ConnectionString) of
      0: // 非Access数据库
        begin
          if Pos('SQL Server', FDBConnectionManager.DatabaseName) > 0 then
          begin
            // SQL Server
            Query.SQL.Text := 
              'SELECT COLUMN_NAME, DATA_TYPE, ISNULL(CHARACTER_MAXIMUM_LENGTH, 0), IS_NULLABLE ' +
              'FROM INFORMATION_SCHEMA.COLUMNS ' +
              'WHERE TABLE_NAME = :TableName ' +
              'ORDER BY ORDINAL_POSITION';
            Query.Parameters.ParamByName('TableName').Value := ATableName;
          end
          else
          begin
            // SQLite或其他 - 这里需要特别处理SQLite
            if Pos('SQLite', FDBConnectionManager.DatabaseName) > 0 then
            begin
              Query.SQL.Text := 'PRAGMA table_info(:TableName)';
              Query.Parameters.ParamByName('TableName').Value := ATableName;
            end
            else
            begin
              // 其他数据库
              Query.SQL.Text := 
                'SELECT COLUMN_NAME, DATA_TYPE, IFNULL(CHARACTER_MAXIMUM_LENGTH, 0), IS_NULLABLE ' +
                'FROM INFORMATION_SCHEMA.COLUMNS ' +
                'WHERE TABLE_NAME = :TableName ' +
                'ORDER BY ORDINAL_POSITION';
              Query.Parameters.ParamByName('TableName').Value := ATableName;
            end;
          end;
        end;
      else // Access数据库
        begin
          // 对于Access数据库，我们需要使用特殊方法
          Query.SQL.Text := 
            'SELECT ColumnName, TypeName, Size ' +
            'FROM MSysColumns ' +
            'WHERE Id = (SELECT Id FROM MSysObjects WHERE Name=:TableName AND Type=1)';
          Query.Parameters.ParamByName('TableName').Value := ATableName;
        end;
    end;
    
    Query.Open;
    AFields.Clear;
    
    while not Query.Eof do
    begin
      if Pos('Microsoft.ACE.OLEDB', FDBConnectionManager.FConnection.ConnectionString) > 0 then
      begin
        // Access
        FieldInfo := TFieldInfo.Create(
          Query.Fields[0].AsString,     // Column Name
          Query.Fields[1].AsString,     // Data Type
          Query.Fields[2].AsInteger,    // Size
          True                          // Assume nullable for Access
        );
      end
      else if Pos('SQL Server', FDBConnectionManager.DatabaseName) > 0 then
      begin
        // SQL Server
        FieldInfo := TFieldInfo.Create(
          Query.Fields[0].AsString,     // Column Name
          Query.Fields[1].AsString,     // Data Type
          Query.Fields[2].AsInteger,    // Size
          SameText(Query.Fields[3].AsString, 'YES')  // Is Nullable
        );
      end
      else
      begin
        // SQLite
        FieldInfo := TFieldInfo.Create(
          Query.Fields[1].AsString,     // Column Name (in pragma result, name is at index 1)
          Query.Fields[2].AsString,     // Data Type
          0,                            // Size (not available in pragma)
          Query.Fields[3].AsInteger = 1 // Not Null (in pragma result, notnull is at index 3)
        );
      end;
      
      AFields.AddObject(FieldInfo.Name, FieldInfo);
      Query.Next;
    end;
  except
    on E: Exception do
    begin
      // 发生错误时清空结果
      AFields.Clear;
      raise Exception.Create('Error retrieving table fields: ' + E.Message);
    end;
  end;
end;

end.