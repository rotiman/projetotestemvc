unit Model.Connection;

interface

uses
  System.SysUtils, System.Classes, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef, FireDAC.Stan.ExprFuncs, FireDAC.VCLUI.Wait,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt,
  Data.DB, FireDAC.Comp.DataSet, FireDAC.Comp.Client, Model.Interfaces,
  FireDAC.Phys.SQLiteWrapper.Stat;

type
  TdmConnection = class(TDataModule, IConnection)
    FDConnection: TFDConnection;
    FDPhysSQLiteDriverLink: TFDPhysSQLiteDriverLink;
    FDQuery: TFDQuery;
    FDTransaction: TFDTransaction;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    FDatabasePath: string;
    procedure ConfigurarConexao;
    procedure CriarTabelasSeNaoExistirem;
  public
    // Implementação da interface IConnection
    function IsConnected: Boolean;
    procedure Connect;
    procedure Disconnect;
    function ExecuteSQL(const ASQL: string): Boolean;
    function ExecuteQuery(const ASQL: string): Boolean;
    procedure StartTransaction;
    procedure Commit;
    procedure Rollback;
    function InTransaction: Boolean;
    
    // Métodos específicos do DataModule
    function GetQuery: TFDQuery;
    function GetConnection: TFDConnection;
  end;

var
  dmConnection: TdmConnection;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

{ TdmConnection }

procedure TdmConnection.DataModuleCreate(Sender: TObject);
begin
  FDatabasePath := ExtractFilePath(ParamStr(0)) + 'rotiman.db';
  ConfigurarConexao;
  Connect;
  CriarTabelasSeNaoExistirem;
end;

procedure TdmConnection.DataModuleDestroy(Sender: TObject);
begin
  if IsConnected then
    Disconnect;
end;

procedure TdmConnection.ConfigurarConexao;
begin
  try
    FDConnection.Params.Clear;
    FDConnection.Params.Add('Database=' + FDatabasePath);
    FDConnection.Params.Add('DriverID=SQLite');
    FDConnection.Params.Add('LockingMode=Normal');
    FDConnection.Params.Add('Synchronous=Normal');
    FDConnection.Params.Add('JournalMode=WAL');
    FDConnection.Params.Add('BusyTimeout=30000');
    
    FDPhysSQLiteDriverLink.VendorLib := 'c:\sqlite\sqlite3.dll';

    FDTransaction.Connection := FDConnection;
    FDConnection.Transaction := FDTransaction;

    FDQuery.Connection := FDConnection;
    FDQuery.Transaction := FDTransaction;
  except
    on E: Exception do
      raise Exception.Create('Erro ao configurar conexão: ' + E.Message);
  end;
end;

procedure TdmConnection.CriarTabelasSeNaoExistirem;
var
  SQL: string;
begin
  try
    SQL := 'CREATE TABLE IF NOT EXISTS cliente (' +
           'codigo INTEGER PRIMARY KEY NOT NULL, ' +
           'nome VARCHAR(100) NOT NULL, ' +
           'cidade VARCHAR(50) NOT NULL, ' +
           'uf VARCHAR(2) NOT NULL)';

    ExecuteSQL(SQL);

    SQL := 'CREATE INDEX IF NOT EXISTS idx_cliente_nome ON cliente(nome)';
    ExecuteSQL(SQL);

    SQL := 'CREATE INDEX IF NOT EXISTS idx_cliente_cidade ON cliente(cidade)';
    ExecuteSQL(SQL);

    SQL := 'CREATE TABLE IF NOT EXISTS produtos (' +
           'codigo INTEGER PRIMARY KEY NOT NULL, ' +
           'descricao VARCHAR(200) NOT NULL, ' +
           'preco_venda DECIMAL(10,2) NOT NULL DEFAULT 0.00)';

    ExecuteSQL(SQL);

    SQL := 'CREATE INDEX IF NOT EXISTS idx_produtos_descricao ON produtos(descricao)';
    ExecuteSQL(SQL);

    SQL := 'CREATE TABLE IF NOT EXISTS pedido (' +
           'numero_pedido INTEGER PRIMARY KEY AUTOINCREMENT, ' +
           'codigo_cliente INTEGER NOT NULL, ' +
           'data_pedido DATE DEFAULT CURRENT_DATE, ' +
           'total_pedido REAL DEFAULT 0, ' +
           'FOREIGN KEY(codigo_cliente) REFERENCES cliente(codigo))';

    ExecuteSQL(SQL);

    SQL := 'CREATE TABLE IF NOT EXISTS item_pedido (' +
           'id_item INTEGER PRIMARY KEY AUTOINCREMENT, ' +
           'numero_pedido INTEGER NOT NULL, ' +
           'codigo_produto INTEGER NOT NULL, ' +
           'quantidade INTEGER NOT NULL CHECK(quantidade > 0), ' +
           'valor_unitario REAL NOT NULL CHECK(valor_unitario >= 0), ' +
           'total_item REAL GENERATED ALWAYS AS (quantidade * valor_unitario) VIRTUAL, ' +
           'FOREIGN KEY(codigo_produto) REFERENCES produtos(codigo), ' +
           'FOREIGN KEY(numero_pedido) REFERENCES pedido(numero_pedido))';

    ExecuteSQL(SQL);

    SQL := 'CREATE INDEX IF NOT EXISTS idx_pedido_cliente ON pedido(codigo_cliente)';
    ExecuteSQL(SQL);

    SQL := 'CREATE INDEX IF NOT EXISTS idx_pedido_data ON pedido(data_pedido)';
    ExecuteSQL(SQL);

    SQL := 'CREATE INDEX IF NOT EXISTS idx_item_pedido_numero ON item_pedido(numero_pedido)';
    ExecuteSQL(SQL);

    SQL := 'CREATE INDEX IF NOT EXISTS idx_item_pedido_produto ON item_pedido(codigo_produto)';
    ExecuteSQL(SQL);

  except
    on E: Exception do
      raise Exception.Create('Erro ao criar tabelas: ' + E.Message);
  end;
end;

procedure TdmConnection.Commit;
begin
  try
    if InTransaction then
      FDTransaction.Commit;
  except
    on E: Exception do
      raise Exception.Create('Erro ao confirmar transação: ' + E.Message);
  end;
end;

procedure TdmConnection.Connect;
begin
  try
    if not IsConnected then
    begin
      FDConnection.Connected := True;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao conectar com o banco de dados: ' + E.Message);
  end;
end;

procedure TdmConnection.Disconnect;
begin
  try
    if IsConnected then
    begin
      if InTransaction then
        Rollback;
      FDConnection.Connected := False;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao desconectar do banco de dados: ' + E.Message);
  end;
end;

function TdmConnection.ExecuteQuery(const ASQL: string): Boolean;
begin
  Result := False;
  try
    if not IsConnected then
      Connect;

    FDQuery.Close;
    FDQuery.SQL.Clear;
    FDQuery.SQL.Text := ASQL;
    FDQuery.Open;

    Result := not FDQuery.Eof;
  except
    on E: Exception do
    begin
      Result := False;
      raise Exception.Create('Erro ao executar consulta: ' + E.Message + ' SQL: ' + ASQL);
    end;
  end;
end;

function TdmConnection.ExecuteSQL(const ASQL: string): Boolean;
begin
  Result := False;
  try
    if not IsConnected then
      Connect;
      
    FDQuery.Close;
    FDQuery.SQL.Clear;
    FDQuery.SQL.Text := ASQL;
    FDQuery.ExecSQL;
    
    Result := True;
  except
    on E: Exception do
    begin
      Result := False;
      raise Exception.Create('Erro ao executar comando SQL: ' + E.Message + ' SQL: ' + ASQL);
    end;
  end;
end;

function TdmConnection.GetConnection: TFDConnection;
begin
  Result := FDConnection;
end;

function TdmConnection.GetQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FDConnection;
  Result.Transaction := FDTransaction;
end;

function TdmConnection.InTransaction: Boolean;
begin
  Result := FDTransaction.Active;
end;

function TdmConnection.IsConnected: Boolean;
begin
  Result := FDConnection.Connected;
end;

procedure TdmConnection.Rollback;
begin
  try
    if InTransaction then
      FDTransaction.Rollback;
  except
    on E: Exception do
      raise Exception.Create('Erro ao desfazer transação: ' + E.Message);
  end;
end;

procedure TdmConnection.StartTransaction;
begin
  try
    if not InTransaction then
      FDTransaction.StartTransaction;
  except
    on E: Exception do
      raise Exception.Create('Erro ao iniciar transação: ' + E.Message);
  end;
end;

end.