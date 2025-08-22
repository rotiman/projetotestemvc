unit Model.Produto;

interface

uses
  Model.Interfaces,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  System.SysUtils;

type
  // Interface para entidade Produto
  IProduto = interface
    ['{F3E8D1C4-9B7A-4E6F-8C2D-5A3B1F4E7C9A}']
    function GetCodigo: Integer;
    function GetDescricao: string;
    function GetPrecoVenda: Currency;
    procedure SetCodigo(const Value: Integer);
    procedure SetDescricao(const Value: string);
    procedure SetPrecoVenda(const Value: Currency);
    
    property Codigo: Integer read GetCodigo write SetCodigo;
    property Descricao: string read GetDescricao write SetDescricao;
    property PrecoVenda: Currency read GetPrecoVenda write SetPrecoVenda;
  end;

  // Interface para repositório de Produto
  IProdutoRepository = interface
    ['{A7B4E2F5-8C6D-4A9B-9E1F-2C3D4E5F6A7B}']
    function Inserir(const AProduto: IProduto): Boolean;
    function Alterar(const AProduto: IProduto): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    function BuscarPorCodigo(const ACodigo: Integer): IProduto;
    function BuscarPorDescricao(const ADescricao: string): TList<IProduto>;
    function ListarTodos: TList<IProduto>;
    function Existe(const ACodigo: Integer): Boolean;
  end;

  // Interface para serviços de Produto
  IProdutoService = interface
    ['{B8C5F3A6-9D7E-4B1C-AF2D-3E4F5A6B7C8D}']
    function CriarProduto: IProduto;
    function SalvarProduto(const AProduto: IProduto): Boolean;
    function ExcluirProduto(const ACodigo: Integer): Boolean;
    function BuscarProduto(const ACodigo: Integer): IProduto;
    function BuscarProdutosPorDescricao(const ADescricao: string): TList<IProduto>;
    function ListarProdutos: TList<IProduto>;
    function ValidarProduto(const AProduto: IProduto): string;
  end;

  // Implementação da entidade Produto
  TProduto = class(TInterfacedObject, IProduto)
  private
    FCodigo: Integer;
    FDescricao: string;
    FPrecoVenda: Currency;
  public
    constructor Create;
    destructor Destroy; override;
    
    // Implementação da interface IProduto
    function GetCodigo: Integer;
    function GetDescricao: string;
    function GetPrecoVenda: Currency;
    procedure SetCodigo(const Value: Integer);
    procedure SetDescricao(const Value: string);
    procedure SetPrecoVenda(const Value: Currency);
    
    property Codigo: Integer read GetCodigo write SetCodigo;
    property Descricao: string read GetDescricao write SetDescricao;
    property PrecoVenda: Currency read GetPrecoVenda write SetPrecoVenda;
  end;

  // Implementação do repositório de Produto
  TProdutoRepository = class(TInterfacedObject, IProdutoRepository)
  private
    FConnection: IConnection;
  public
    constructor Create(AConnection: IConnection);
    destructor Destroy; override;
    
    // Implementação da interface IProdutoRepository
    function Inserir(const AProduto: IProduto): Boolean;
    function Alterar(const AProduto: IProduto): Boolean;
    function Excluir(const ACodigo: Integer): Boolean;
    function BuscarPorCodigo(const ACodigo: Integer): IProduto;
    function BuscarPorDescricao(const ADescricao: string): TList<IProduto>;
    function ListarTodos: TList<IProduto>;
    function Existe(const ACodigo: Integer): Boolean;
  end;

  // Implementação dos serviços de Produto
  TProdutoService = class(TInterfacedObject, IProdutoService)
  private
    FRepository: IProdutoRepository;
  public
    constructor Create(ARepository: IProdutoRepository);
    destructor Destroy; override;
    
    // Implementação da interface IProdutoService
    function CriarProduto: IProduto;
    function SalvarProduto(const AProduto: IProduto): Boolean;
    function ExcluirProduto(const ACodigo: Integer): Boolean;
    function BuscarProduto(const ACodigo: Integer): IProduto;
    function BuscarProdutosPorDescricao(const ADescricao: string): TList<IProduto>;
    function ListarProdutos: TList<IProduto>;
    function ValidarProduto(const AProduto: IProduto): string;
  end;

implementation

uses
  Model.Connection, Data.DB;

{ TProduto }

constructor TProduto.Create;
begin
  inherited Create;
  FCodigo := 0;
  FDescricao := '';
  FPrecoVenda := 0;
end;

destructor TProduto.Destroy;
begin
  inherited Destroy;
end;

function TProduto.GetCodigo: Integer;
begin
  Result := FCodigo;
end;

function TProduto.GetDescricao: string;
begin
  Result := FDescricao;
end;

function TProduto.GetPrecoVenda: Currency;
begin
  Result := FPrecoVenda;
end;

procedure TProduto.SetCodigo(const Value: Integer);
begin
  FCodigo := Value;
end;

procedure TProduto.SetDescricao(const Value: string);
begin
  FDescricao := Value;
end;

procedure TProduto.SetPrecoVenda(const Value: Currency);
begin
  FPrecoVenda := Value;
end;

{ TProdutoRepository }

constructor TProdutoRepository.Create(AConnection: IConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

destructor TProdutoRepository.Destroy;
begin
  inherited Destroy;
end;

function TProdutoRepository.Inserir(const AProduto: IProduto): Boolean;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := False;
  try
    FConnection.StartTransaction;
    try
      SQL := 'INSERT INTO produtos (codigo, descricao, preco_venda) '
           + ' VALUES (:codigo, :descricao, :preco_venda)';
      Query := FConnection.GetQuery;
      try
        Query.SQL.Text := SQL;
        Query.ParamByName('codigo').AsInteger := AProduto.Codigo;
        Query.ParamByName('descricao').AsString := AProduto.Descricao;
        Query.ParamByName('preco_venda').AsCurrency := AProduto.PrecoVenda;
        Query.ExecSQL;
        FConnection.Commit;
        Result := True;
      finally
        Query.Free;
      end;
    except
      FConnection.Rollback;
      raise;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao inserir produto: ' + E.Message);
  end;
end;

function TProdutoRepository.Alterar(const AProduto: IProduto): Boolean;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := False;
  try
    FConnection.StartTransaction;
    try
      SQL := 'UPDATE produtos '
           + 'SET descricao = ' + QuotedStr(AProduto.Descricao)
           + '  , preco_venda = :preco_venda '
           + 'WHERE codigo = ' + IntToStr(AProduto.Codigo);
      Query := FConnection.GetQuery;
      try
        Query.SQL.Text := SQL;
        Query.ParamByName('preco_venda').AsCurrency := AProduto.PrecoVenda;
        Query.ExecSQL;
        FConnection.Commit;
        Result := Query.RowsAffected > 0;
      finally
        Query.Free;
      end;
    except
      FConnection.Rollback;
      raise;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao alterar produto: ' + E.Message);
  end;
end;

function TProdutoRepository.Excluir(const ACodigo: Integer): Boolean;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := False;
  try
    FConnection.StartTransaction;
    try
      SQL := 'DELETE FROM produtos WHERE codigo = ' + IntToStr(ACodigo);
      Query := FConnection.GetQuery;
      try
        Query.SQL.Text := SQL;
        Query.ExecSQL;
        FConnection.Commit;
        Result := Query.RowsAffected > 0;
      finally
        Query.Free;
      end;
    except
      FConnection.Rollback;
      raise;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao excluir produto: ' + E.Message);
  end;
end;

function TProdutoRepository.BuscarPorCodigo(const ACodigo: Integer): IProduto;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := nil;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT codigo, descricao, preco_venda FROM produtos WHERE codigo = ' + IntToStr(ACodigo);

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.Open;
      
      if not Query.IsEmpty then
      begin
        Result := TProduto.Create;
        Result.Codigo := Query.FieldByName('codigo').AsInteger;
        Result.Descricao := Query.FieldByName('descricao').AsString;
        Result.PrecoVenda := Query.FieldByName('preco_venda').AsCurrency;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar produto por código: ' + E.Message);
  end;
end;

function TProdutoRepository.BuscarPorDescricao(const ADescricao: string): TList<IProduto>;
var
  SQL: string;
  Query: TFDQuery;
  Produto: IProduto;
begin
  Result := TList<IProduto>.Create;
  try
    SQL := 'SELECT codigo, descricao, preco_venda FROM produtos WHERE descricao LIKE :descricao ORDER BY descricao';
    Query := FConnection.GetQuery;
    try
      Query.SQL.Text := SQL;
      Query.ParamByName('descricao').AsString := '%' + ADescricao + '%';
      Query.Open;
      
      while not Query.Eof do
      begin
        Produto := TProduto.Create;
        Produto.Codigo := Query.FieldByName('codigo').AsInteger;
        Produto.Descricao := Query.FieldByName('descricao').AsString;
        Produto.PrecoVenda := Query.FieldByName('preco_venda').AsCurrency;
        Result.Add(Produto);
        Query.Next;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
    begin
      Result.Free;
      raise Exception.Create('Erro ao buscar produtos por descrição: ' + E.Message);
    end;
  end;
end;

function TProdutoRepository.ListarTodos: TList<IProduto>;
var
  SQL: string;
  Query: TFDQuery;
  Produto: IProduto;
begin
  Result := TList<IProduto>.Create;
  try
    SQL := 'SELECT codigo, descricao, preco_venda FROM produtos ORDER BY descricao';
    Query := FConnection.GetQuery;
    try
      Query.SQL.Text := SQL;
      Query.Open;
      
      while not Query.Eof do
      begin
        Produto := TProduto.Create;
        Produto.Codigo := Query.FieldByName('codigo').AsInteger;
        Produto.Descricao := Query.FieldByName('descricao').AsString;
        Produto.PrecoVenda := Query.FieldByName('preco_venda').AsCurrency;
        Result.Add(Produto);
        Query.Next;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
    begin
      Result.Free;
      raise Exception.Create('Erro ao listar produtos: ' + E.Message);
    end;
  end;
end;

function TProdutoRepository.Existe(const ACodigo: Integer): Boolean;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := False;
  try
    SQL := 'SELECT 1 FROM produtos WHERE codigo = :codigo';
    Query := FConnection.GetQuery;
    try
      Query.SQL.Text := SQL;
      Query.ParamByName('codigo').AsInteger := ACodigo;
      Query.Open;
      Result := not Query.IsEmpty;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao verificar se produto existe: ' + E.Message);
  end;
end;

{ TProdutoService }

constructor TProdutoService.Create(ARepository: IProdutoRepository);
begin
  inherited Create;
  FRepository := ARepository;
end;

destructor TProdutoService.Destroy;
begin
  inherited Destroy;
end;

function TProdutoService.CriarProduto: IProduto;
begin
  Result := TProduto.Create;
end;

function TProdutoService.SalvarProduto(const AProduto: IProduto): Boolean;
var
  MensagemValidacao: string;
begin
  Result := False;
  try
    MensagemValidacao := ValidarProduto(AProduto);
    if MensagemValidacao <> '' then
      raise Exception.Create(MensagemValidacao);

    if FRepository.Existe(AProduto.Codigo) then
      Result := FRepository.Alterar(AProduto)
    else
      Result := FRepository.Inserir(AProduto);
  except
    on E: Exception do
      raise Exception.Create('Erro ao salvar produto: ' + E.Message);
  end;
end;

function TProdutoService.ExcluirProduto(const ACodigo: Integer): Boolean;
begin
  Result := False;
  try
    if ACodigo <= 0 then
      raise Exception.Create('Código do produto deve ser maior que zero');

    if not FRepository.Existe(ACodigo) then
      raise Exception.Create('Produto não encontrado');
    
    Result := FRepository.Excluir(ACodigo);
  except
    on E: Exception do
      raise Exception.Create('Erro ao excluir produto: ' + E.Message);
  end;
end;

function TProdutoService.BuscarProduto(const ACodigo: Integer): IProduto;
begin
  try
    if ACodigo <= 0 then
      raise Exception.Create('Código do produto deve ser maior que zero');
    
    Result := FRepository.BuscarPorCodigo(ACodigo);
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar produto: ' + E.Message);
  end;
end;

function TProdutoService.BuscarProdutosPorDescricao(const ADescricao: string): TList<IProduto>;
begin
  try
    if Trim(ADescricao) = '' then
      raise Exception.Create('Descrição não pode estar vazia');
    
    Result := FRepository.BuscarPorDescricao(ADescricao);
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar produtos por descrição: ' + E.Message);
  end;
end;

function TProdutoService.ListarProdutos: TList<IProduto>;
begin
  try
    Result := FRepository.ListarTodos;
  except
    on E: Exception do
      raise Exception.Create('Erro ao listar produtos: ' + E.Message);
  end;
end;

function TProdutoService.ValidarProduto(const AProduto: IProduto): string;
begin
  Result := '';
  
  if AProduto = nil then
  begin
    Result := 'Produto nao pode ser nulo';
    Exit;
  end;
  
  if AProduto.Codigo <= 0 then
  begin
    Result := 'Código do produto deve ser maior que zero';
    Exit;
  end;
  
  if Trim(AProduto.Descricao) = '' then
  begin
    Result := 'Descrição do produto é obrigatória';
    Exit;
  end;
  
  if Length(Trim(AProduto.Descricao)) > 100 then
  begin
    Result := 'Descrição do produto não pode ter mais de 100 caracteres';
    Exit;
  end;
  
  if AProduto.PrecoVenda < 0 then
  begin
    Result := 'Preço de venda não pode ser negativo';
    Exit;
  end;
end;

end.