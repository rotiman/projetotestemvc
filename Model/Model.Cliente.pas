unit Model.Cliente;

interface

uses
  Model.Interfaces,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  System.SysUtils;

type
  // Implementação da entidade Cliente
  TCliente = class(TInterfacedObject, ICliente)
  private
    FCodigo: Integer;
    FNome: string;
    FCidade: string;
    FUF: string;
  public
    constructor Create;
    destructor Destroy; override;
    
    // Implementação da interface ICliente
    function GetCodigo: Integer;
    function GetNome: string;
    function GetCidade: string;
    function GetUF: string;
    procedure SetCodigo(const Value: Integer);
    procedure SetNome(const Value: string);
    procedure SetCidade(const Value: string);
    procedure SetUF(const Value: string);
    
    property Codigo: Integer read GetCodigo write SetCodigo;
    property Nome: string read GetNome write SetNome;
    property Cidade: string read GetCidade write SetCidade;
    property UF: string read GetUF write SetUF;
  end;

  // Implementação do repositório de Cliente
  TClienteRepository = class(TInterfacedObject, IClienteRepository)
  private
    FConnection: IConnection;
  public
    constructor Create(AConnection: IConnection);
    destructor Destroy; override;
    
    // Implementação da interface IClienteRepository
    function Inserir(const ACliente: ICliente): Boolean;
    function Alterar(const ACliente: ICliente): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    function BuscarPorCodigo(const ACodigo: Integer): ICliente;
    function BuscarPorNome(const ANome: string): TList<ICliente>;
    function ListarTodos: TList<ICliente>;
    function Existe(const ACodigo: Integer): Boolean;
  end;

  // Implementação dos serviços de Cliente
  TClienteService = class(TInterfacedObject, IClienteService)
  private
    FRepository: IClienteRepository;
  public
    constructor Create(ARepository: IClienteRepository);
    destructor Destroy; override;
    
    // Implementação da interface IClienteService
    function CriarCliente: ICliente;
    function SalvarCliente(const ACliente: ICliente): Boolean;
    function ExcluirCliente(const ACodigo: Integer): Boolean;
    function BuscarCliente(const ACodigo: Integer): ICliente;
    function BuscarClientesPorNome(const ANome: string): TList<ICliente>;
    function ListarClientes: TList<ICliente>;
    function ValidarCliente(const ACliente: ICliente): string;
  end;

implementation

uses
  Model.Connection, Data.DB;

{ TCliente }

constructor TCliente.Create;
begin
  inherited Create;
  FCodigo := 0;
  FNome := '';
  FCidade := '';
  FUF := '';
end;

destructor TCliente.Destroy;
begin
  inherited Destroy;
end;

function TCliente.GetCidade: string;
begin
  Result := FCidade;
end;

function TCliente.GetCodigo: Integer;
begin
  Result := FCodigo;
end;

function TCliente.GetNome: string;
begin
  Result := FNome;
end;

function TCliente.GetUF: string;
begin
  Result := FUF;
end;

procedure TCliente.SetCidade(const Value: string);
begin
  FCidade := Value;
end;

procedure TCliente.SetCodigo(const Value: Integer);
begin
  FCodigo := Value;
end;

procedure TCliente.SetNome(const Value: string);
begin
  FNome := Value;
end;

procedure TCliente.SetUF(const Value: string);
begin
  FUF := Value;
end;

{ TClienteRepository }

constructor TClienteRepository.Create(AConnection: IConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

destructor TClienteRepository.Destroy;
begin
  FConnection := nil;
  inherited Destroy;
end;

function TClienteRepository.Alterar(const ACliente: ICliente): Boolean;
var
  SQL: string;
begin
  Result := False;
  try
    SQL := 'UPDATE cliente '
         + ' SET nome = '     + QuotedStr(ACliente.Nome)
         + '   , cidade = '   + QuotedStr(ACliente.Cidade)
         + '   , uf = '       + QuotedStr(ACliente.UF)
         + ' WHERE codigo = ' + ACliente.Codigo.ToString;

    FConnection.StartTransaction;
    try
      Result := FConnection.ExecuteSQL(SQL);
      
      if Result then
        FConnection.Commit
      else
        FConnection.Rollback;
    except
      FConnection.Rollback;
      raise;
    end;
  except
    on E: Exception do
    begin
      Result := False;
      raise Exception.Create('Erro ao alterar cliente: ' + E.Message);
    end;
  end;
end;

function TClienteRepository.BuscarPorCodigo(const ACodigo: Integer): ICliente;
var
  SQL: string;
  Cliente: ICliente;
  Query: TFDQuery;
begin
  Result := nil;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;
      
    SQL := 'SELECT codigo, nome, cidade, uf FROM cliente WHERE codigo = ' + IntToStr(ACodigo);
    
    Query := FConnection.GetQuery;
    Query.SQL.Text := SQL;
    Query.Open;
    
    if not Query.IsEmpty then
    begin
      Cliente := TCliente.Create;
      Cliente.Codigo := Query.FieldByName('codigo').AsInteger;
      Cliente.Nome := Query.FieldByName('nome').AsString;
      Cliente.Cidade := Query.FieldByName('cidade').AsString;
      Cliente.UF := Query.FieldByName('uf').AsString;
      Result := Cliente;
    end;
    
    Query.Close;
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar cliente: ' + E.Message);
  end;
end;

function TClienteRepository.BuscarPorNome(const ANome: string): TList<ICliente>;
var
  SQL: string;
  Cliente: ICliente;
  Query: TFDQuery;
begin
  Result := TList<ICliente>.Create;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT codigo, nome, cidade, uf '
         + 'FROM cliente '
         + 'WHERE nome LIKE ''%' + ANome + '%''';

    Query := FConnection.GetQuery;
    Query.SQL.Text := SQL;
    Query.Open;

    if not Query.IsEmpty then
    begin
      Cliente := TCliente.Create;
      Cliente.Codigo := Query.FieldByName('codigo').AsInteger;
      Cliente.Nome   := Query.FieldByName('nome').AsString;
      Cliente.Cidade := Query.FieldByName('cidade').AsString;
      Cliente.UF     := Query.FieldByName('uf').AsString;
      Result.Add(Cliente);
    end;

    Query.Close;
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar cliente: ' + E.Message);
  end;
end;

function TClienteRepository.Excluir(const ACodigo: Integer): Boolean;
var
  SQL: string;
begin
  Result := False;
  try
    SQL := 'DELETE FROM cliente WHERE codigo = ' + IntToStr(ACodigo);
    
    FConnection.StartTransaction;
    try
      Result := FConnection.ExecuteSQL(SQL);
      
      if Result then
        FConnection.Commit
      else
        FConnection.Rollback;
    except
      FConnection.Rollback;
      raise;
    end;
  except
    on E: Exception do
    begin
      Result := False;
      raise Exception.Create('Erro ao excluir cliente: ' + E.Message);
    end;
  end;
end;

function TClienteRepository.Existe(const ACodigo: Integer): Boolean;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := False;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;
      
    SQL := 'SELECT codigo FROM cliente WHERE codigo = ' + IntToStr(ACodigo);
    
    Query := FConnection.GetQuery;
    Query.SQL.Text := SQL;
    Query.Open;
    
    Result := not Query.IsEmpty;
    
    Query.Close;
  except
    on E: Exception do
      raise Exception.Create('Erro ao verificar existência do cliente: ' + E.Message);
  end;
end;

function TClienteRepository.Inserir(const ACliente: ICliente): Boolean;
var
  SQL: string;
begin
  Result := False;
  try
    SQL := 'INSERT INTO cliente (codigo, nome, cidade, uf) '
         + ' VALUES ( '
         + ACliente.Codigo.ToString   + ', '
         + QuotedStr(ACliente.Nome)   + ', '
         + QuotedStr(ACliente.Cidade) + ', '
         + QuotedStr(ACliente.UF)
         + ')';
    
    FConnection.StartTransaction;
    try
      Result := FConnection.ExecuteSQL(SQL);
      
      if Result then
        FConnection.Commit
      else
        FConnection.Rollback;
    except
      FConnection.Rollback;
      raise;
    end;
  except
    on E: Exception do
    begin
      Result := False;
      raise Exception.Create('Erro ao inserir cliente: ' + E.Message);
    end;
  end;
end;

function TClienteRepository.ListarTodos: TList<ICliente>;
var
  SQL: string;
  Lista: TList<ICliente>;
  Query: TFDQuery;
  Cliente: ICliente;
begin
  Lista := TList<ICliente>.Create;
  try
    SQL := 'SELECT codigo, nome, cidade, uf FROM cliente ORDER BY nome';

    if not FConnection.IsConnected then
      FConnection.Connect;

    Query := FConnection.GetQuery;
    Query.Close;
    Query.SQL.Clear;
    Query.SQL.Text := SQL;
    Query.Open;

    while not Query.Eof do
    begin
      Cliente := TCliente.Create;

      Cliente.Codigo := Query.FieldByName('codigo').AsInteger;
      Cliente.Nome := Query.FieldByName('nome').AsString;
      Cliente.Cidade := Query.FieldByName('cidade').AsString;
      Cliente.UF := Query.FieldByName('uf').AsString;

      Lista.Add(Cliente);

      Query.Next;
    end;

    Query.Close;
    Result := Lista;
  except
    on E: Exception do
    begin
      Lista.Free;
      raise Exception.Create('Erro ao listar clientes: ' + E.Message);
    end;
  end;
end;

{ TClienteService }

constructor TClienteService.Create(ARepository: IClienteRepository);
begin
  inherited Create;
  FRepository := ARepository;
end;

destructor TClienteService.Destroy;
begin
  FRepository := nil;
  inherited Destroy;
end;

function TClienteService.BuscarCliente(const ACodigo: Integer): ICliente;
begin
  try
    Result := FRepository.BuscarPorCodigo(ACodigo);
  except
    on E: Exception do
      raise Exception.Create('Erro no serviço ao buscar cliente: ' + E.Message);
  end;
end;

function TClienteService.BuscarClientesPorNome(const ANome: string): TList<ICliente>;
begin
  try
    if Trim(ANome) = '' then
      raise Exception.Create('Nome não pode estar vazio para busca');
      
    Result := FRepository.BuscarPorNome(ANome);
  except
    on E: Exception do
      raise Exception.Create('Erro no serviço ao buscar clientes por nome: ' + E.Message);
  end;
end;

function TClienteService.CriarCliente: ICliente;
begin
  Result := TCliente.Create;
end;

function TClienteService.ExcluirCliente(const ACodigo: Integer): Boolean;
var
  MsgValidacao: string;
begin
  Result := False;
  try
    if ACodigo <= 0 then
    begin
      raise Exception.Create('Código do cliente deve ser maior que zero');
    end;
    
    if not FRepository.Existe(ACodigo) then
    begin
      raise Exception.Create('Cliente não encontrado');
    end;
    
    Result := FRepository.Excluir(ACodigo);
  except
    on E: Exception do
      raise Exception.Create('Erro no serviço ao excluir cliente: ' + E.Message);
  end;
end;

function TClienteService.ListarClientes: TList<ICliente>;
begin
  try
    Result := FRepository.ListarTodos;
  except
    on E: Exception do
      raise Exception.Create('Erro no serviço ao listar clientes: ' + E.Message);
  end;
end;

function TClienteService.SalvarCliente(const ACliente: ICliente): Boolean;
var
  MsgValidacao: string;
begin
  Result := False;
  try
    MsgValidacao := ValidarCliente(ACliente);
    if MsgValidacao <> '' then
    begin
      raise Exception.Create(MsgValidacao);
    end;
    
    if FRepository.Existe(ACliente.Codigo) then
      Result := FRepository.Alterar(ACliente)
    else
      Result := FRepository.Inserir(ACliente);
  except
    on E: Exception do
      raise Exception.Create('Erro no serviço ao salvar cliente: ' + E.Message);
  end;
end;

function TClienteService.ValidarCliente(const ACliente: ICliente): string;
begin
  Result := '';
  
  if ACliente = nil then
  begin
    Result := 'Cliente não pode ser nulo';
    Exit;
  end;
  
  if ACliente.Codigo <= 0 then
  begin
    Result := 'Código do cliente deve ser maior que zero';
    Exit;
  end;
  
  if Trim(ACliente.Nome) = '' then
  begin
    Result := 'Nome do cliente é obrigatório';
    Exit;
  end;
  
  if Length(Trim(ACliente.Nome)) < 3 then
  begin
    Result := 'Nome do cliente deve ter pelo menos 3 caracteres';
    Exit;
  end;
  
  if Trim(ACliente.Cidade) = '' then
  begin
    Result := 'Cidade é obrigatória';
    Exit;
  end;
  
  if Trim(ACliente.UF) = '' then
  begin
    Result := 'UF é obrigatória';
    Exit;
  end;
  
  if Length(Trim(ACliente.UF)) <> 2 then
  begin
    Result := 'UF deve ter exatamente 2 caracteres';
    Exit;
  end;
end;

end.