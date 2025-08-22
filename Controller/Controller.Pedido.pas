unit Controller.Pedido;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  Model.Interfaces, Model.Pedido, Model.Connection;

type
  TProdutoInfo = record
    Codigo: Integer;
    Descricao: string;
    PrecoVenda: Currency;
  end;
  
  TControllerPedido = class
  private
    FConnection: IConnection;
    FRepository: IPedidoRepository;
    FService: IPedidoService;
    
    procedure InicializarDependencias;
  public
    constructor Create;
    destructor Destroy; override;
    
    function SalvarPedido(const APedido: IPedido): Boolean;
    function BuscarPedido(const ANumeroPedido: Integer): IPedido;
    function BuscarPedidosPorCliente(const ACodigoCliente: Integer): TList<IPedido>;
    function ListarPedidos: TList<IPedido>;
    function ListarPedidosPorPeriodo(const ADataInicio, ADataFim: TDate): TList<IPedido>;
    function ListarPedidosPorCliente(const ACodigoCliente: Integer; const ADataInicio, ADataFim: TDate): TList<IPedido>;
    function ExcluirPedido(const ANumeroPedido: Integer): Boolean;
    function ValidarPedido(const APedido: IPedido): string;
    
    // Métodos para criar instâncias
    function CriarPedido: IPedido;
    function CriarItemPedido: IItemPedido;
    
    // Métodos auxiliares
    function BuscarNomeCliente(const ACodigoCliente: Integer): string;
    function BuscarClientePorCodigo(const ACodigoCliente: Integer): ICliente;
    function BuscarProduto(const ACodigoProduto: Integer): TProdutoInfo;
    function ListarItensPorPedido(const ANumeroPedido: Integer): TList<IItemPedido>;
  end;

implementation

uses
  Model.Cliente, Model.Produto, FireDAC.Comp.Client;

{ TControllerPedido }

constructor TControllerPedido.Create;
begin
  inherited Create;
  InicializarDependencias;
end;

destructor TControllerPedido.Destroy;
begin
  FService := nil;
  FRepository := nil;
  FConnection := nil;
  inherited Destroy;
end;

procedure TControllerPedido.InicializarDependencias;
begin
  try
    if not Assigned(dmConnection) then
      raise Exception.Create('dmConnection não foi inicializado');

    FConnection := dmConnection;
    if not Assigned(FConnection) then
      raise Exception.Create('Não foi possível obter a conexão do banco de dados');

    FRepository := TPedidoRepository.Create(FConnection);
    FService := TPedidoService.Create(FRepository);
  except
    on E: Exception do
      raise Exception.Create('Erro ao inicializar dependências do Controller de Pedido: ' + E.Message);
  end;
end;

function TControllerPedido.SalvarPedido(const APedido: IPedido): Boolean;
begin
  try
    Result := FService.SalvarPedido(APedido);
  except
    on E: Exception do
      raise Exception.Create('Erro ao salvar pedido: ' + E.Message);
  end;
end;

function TControllerPedido.BuscarPedido(const ANumeroPedido: Integer): IPedido;
begin
  try
    Result := FService.BuscarPedido(ANumeroPedido);
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar pedido: ' + E.Message);
  end;
end;

function TControllerPedido.BuscarPedidosPorCliente(const ACodigoCliente: Integer): TList<IPedido>;
begin
  try
    Result := FService.BuscarPedidosPorCliente(ACodigoCliente);
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar pedidos por cliente: ' + E.Message);
  end;
end;

function TControllerPedido.ListarPedidos: TList<IPedido>;
begin
  try
    Result := FService.ListarPedidos;
  except
    on E: Exception do
      raise Exception.Create('Erro ao listar pedidos: ' + E.Message);
  end;
end;

function TControllerPedido.ExcluirPedido(const ANumeroPedido: Integer): Boolean;
begin
  try
    Result := FService.ExcluirPedido(ANumeroPedido);
  except
    on E: Exception do
      raise Exception.Create('Erro ao excluir pedido: ' + E.Message);
  end;
end;

function TControllerPedido.ValidarPedido(const APedido: IPedido): string;
begin
  try
    Result := FService.ValidarPedido(APedido);
  except
    on E: Exception do
      raise Exception.Create('Erro ao validar pedido: ' + E.Message);
  end;
end;

function TControllerPedido.CriarPedido: IPedido;
begin
  Result := TPedido.Create;
end;

function TControllerPedido.CriarItemPedido: IItemPedido;
begin
  Result := TItemPedido.Create;
end;

function TControllerPedido.BuscarNomeCliente(const ACodigoCliente: Integer): string;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := '';
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT nome FROM cliente WHERE codigo = :codigo';
    
    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('codigo').AsInteger := ACodigoCliente;
      Query.Open;
      
      if not Query.IsEmpty then
        Result := Query.FieldByName('nome').AsString;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar nome do cliente: ' + E.Message);
  end;
end;

function TControllerPedido.BuscarProduto(const ACodigoProduto: Integer): TProdutoInfo;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result.Codigo := 0;
  Result.Descricao := '';
  Result.PrecoVenda := 0;
  
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT codigo, descricao, preco_venda FROM produtos WHERE codigo = :codigo';
    
    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('codigo').AsInteger := ACodigoProduto;
      Query.Open;
      
      if not Query.IsEmpty then
      begin
        Result.Codigo := Query.FieldByName('codigo').AsInteger;
        Result.Descricao := Query.FieldByName('descricao').AsString;
        Result.PrecoVenda := Query.FieldByName('preco_venda').AsCurrency;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar produto: ' + E.Message);
  end;
end;

function TControllerPedido.ListarPedidosPorPeriodo(const ADataInicio, ADataFim: TDate): TList<IPedido>;
begin
  try
    Result := FRepository.BuscarPedidosPorPeriodo(ADataInicio, ADataFim);
  except
    on E: Exception do
    begin
      Result := TList<IPedido>.Create;
      raise Exception.Create('Erro ao listar pedidos por período: ' + E.Message);
    end;
  end;
end;

function TControllerPedido.ListarPedidosPorCliente(const ACodigoCliente: Integer; const ADataInicio, ADataFim: TDate): TList<IPedido>;
begin
  try
    Result := FRepository.BuscarPedidosPorClientePeriodo(ACodigoCliente, ADataInicio, ADataFim);
  except
    on E: Exception do
    begin
      Result := TList<IPedido>.Create;
      raise Exception.Create('Erro ao listar pedidos por cliente e período: ' + E.Message);
    end;
  end;
end;

function TControllerPedido.BuscarClientePorCodigo(const ACodigoCliente: Integer): ICliente;
var
  Query: TFDQuery;
  SQL: string;
begin
  Result := nil;
  
  try
    SQL := 'SELECT codigo, nome, cidade, uf FROM cliente WHERE codigo = :codigo';
    
    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('codigo').AsInteger := ACodigoCliente;
      Query.Open;
      
      if not Query.IsEmpty then
      begin
        Result := TCliente.Create;
        Result.Codigo := Query.FieldByName('codigo').AsInteger;
        Result.Nome := Query.FieldByName('nome').AsString;
        Result.Cidade := Query.FieldByName('cidade').AsString;
        Result.UF := Query.FieldByName('uf').AsString;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar cliente: ' + E.Message);
  end;
end;

function TControllerPedido.ListarItensPorPedido(const ANumeroPedido: Integer): TList<IItemPedido>;
var
  ItemRepository: IItemPedidoRepository;
begin
  try
    ItemRepository := TItemPedidoRepository.Create(FConnection);
    Result := ItemRepository.BuscarPorPedido(ANumeroPedido);
  except
    on E: Exception do
    begin
      Result := TList<IItemPedido>.Create;
      raise Exception.Create('Erro ao listar itens do pedido: ' + E.Message);
    end;
  end;
end;

end.