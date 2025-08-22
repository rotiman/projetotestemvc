unit Model.Pedido;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  FireDAC.Comp.Client, FireDAC.Stan.Param,
  Model.Interfaces;

type
  // Interface para Item do Pedido
  IItemPedido = interface
    ['{B8F5E2A1-4C3D-4E5F-8A9B-1C2D3E4F5A6B}']
    function GetIdItem: Integer;
    function GetNumeroPedido: Integer;
    function GetCodigoProduto: Integer;
    function GetQuantidade: Integer;
    function GetValorUnitario: Currency;
    function GetTotalItem: Currency;
    function GetDescricaoProduto: string;
    
    procedure SetIdItem(const Value: Integer);
    procedure SetNumeroPedido(const Value: Integer);
    procedure SetCodigoProduto(const Value: Integer);
    procedure SetQuantidade(const Value: Integer);
    procedure SetValorUnitario(const Value: Currency);
    procedure SetDescricaoProduto(const Value: string);
    
    property IdItem: Integer read GetIdItem write SetIdItem;
    property NumeroPedido: Integer read GetNumeroPedido write SetNumeroPedido;
    property CodigoProduto: Integer read GetCodigoProduto write SetCodigoProduto;
    property Quantidade: Integer read GetQuantidade write SetQuantidade;
    property ValorUnitario: Currency read GetValorUnitario write SetValorUnitario;
    property TotalItem: Currency read GetTotalItem;
    property DescricaoProduto: string read GetDescricaoProduto write SetDescricaoProduto;
  end;

  // Interface para Pedido
  IPedido = interface
    ['{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}']
    function GetNumeroPedido: Integer;
    function GetCodigoCliente: Integer;
    function GetDataPedido: TDate;
    function GetTotalPedido: Currency;
    function GetNomeCliente: string;
    function GetItens: TList<IItemPedido>;
    
    procedure SetNumeroPedido(const Value: Integer);
    procedure SetCodigoCliente(const Value: Integer);
    procedure SetDataPedido(const Value: TDate);
    procedure SetTotalPedido(const Value: Currency);
    procedure SetNomeCliente(const Value: string);
    
    procedure AdicionarItem(const AItem: IItemPedido);
    procedure RemoverItem(const AIdItem: Integer);
    procedure LimparItens;
    function CalcularTotal: Currency;
    
    property NumeroPedido: Integer read GetNumeroPedido write SetNumeroPedido;
    property CodigoCliente: Integer read GetCodigoCliente write SetCodigoCliente;
    property DataPedido: TDate read GetDataPedido write SetDataPedido;
    property TotalPedido: Currency read GetTotalPedido write SetTotalPedido;
    property NomeCliente: string read GetNomeCliente write SetNomeCliente;
    property Itens: TList<IItemPedido> read GetItens;
  end;

  // Interface para Repository de Item do Pedido
  IItemPedidoRepository = interface
    ['{C1D2E3F4-A5B6-7890-CDEF-123456789ABC}']
    function Inserir(const AItem: IItemPedido): Boolean;
    function Alterar(const AItem: IItemPedido): Boolean;
    function Excluir(const AIdItem: Integer): Boolean;
    function BuscarPorId(const AIdItem: Integer): IItemPedido;
    function BuscarPorPedido(const ANumeroPedido: Integer): TList<IItemPedido>;
  end;

  // Interface para Repository de Pedido
  IPedidoRepository = interface
    ['{D1E2F3A4-B5C6-7890-DEFA-123456789BCD}']
    function Inserir(const APedido: IPedido): Boolean;
    function Alterar(const APedido: IPedido): Boolean;
    function Excluir(const ANumeroPedido: Integer): Boolean;
    function BuscarPorNumero(const ANumeroPedido: Integer): IPedido;
    function BuscarPorCliente(const ACodigoCliente: Integer): TList<IPedido>;
    function BuscarPedidosPorPeriodo(const ADataInicio, ADataFim: TDate): TList<IPedido>;
    function BuscarPedidosPorClientePeriodo(const ACodigoCliente: Integer; const ADataInicio, ADataFim: TDate): TList<IPedido>;
    function ListarTodos: TList<IPedido>;
  end;

  // Interface para Service de Pedido
  IPedidoService = interface
    ['{E1F2A3B4-C5D6-7890-EFAB-123456789CDE}']
    function SalvarPedido(const APedido: IPedido): Boolean;
    function BuscarPedido(const ANumeroPedido: Integer): IPedido;
    function BuscarPedidosPorCliente(const ACodigoCliente: Integer): TList<IPedido>;
    function ListarPedidos: TList<IPedido>;
    function ExcluirPedido(const ANumeroPedido: Integer): Boolean;
    function ValidarPedido(const APedido: IPedido): string;
  end;

  // Implementação da classe Item do Pedido
  TItemPedido = class(TInterfacedObject, IItemPedido)
  private
    FIdItem: Integer;
    FNumeroPedido: Integer;
    FCodigoProduto: Integer;
    FQuantidade: Integer;
    FValorUnitario: Currency;
    FDescricaoProduto: string;
    
    function GetIdItem: Integer;
    function GetNumeroPedido: Integer;
    function GetCodigoProduto: Integer;
    function GetQuantidade: Integer;
    function GetValorUnitario: Currency;
    function GetTotalItem: Currency;
    function GetDescricaoProduto: string;
    
    procedure SetIdItem(const Value: Integer);
    procedure SetNumeroPedido(const Value: Integer);
    procedure SetCodigoProduto(const Value: Integer);
    procedure SetQuantidade(const Value: Integer);
    procedure SetValorUnitario(const Value: Currency);
    procedure SetDescricaoProduto(const Value: string);
  public
    constructor Create;
    destructor Destroy; override;
  end;

  // Implementação da classe Pedido
  TPedido = class(TInterfacedObject, IPedido)
  private
    FNumeroPedido: Integer;
    FCodigoCliente: Integer;
    FDataPedido: TDate;
    FTotalPedido: Currency;
    FNomeCliente: string;
    FItens: TList<IItemPedido>;
    
    function GetNumeroPedido: Integer;
    function GetCodigoCliente: Integer;
    function GetDataPedido: TDate;
    function GetTotalPedido: Currency;
    function GetNomeCliente: string;
    function GetItens: TList<IItemPedido>;
    
    procedure SetNumeroPedido(const Value: Integer);
    procedure SetCodigoCliente(const Value: Integer);
    procedure SetDataPedido(const Value: TDate);
    procedure SetTotalPedido(const Value: Currency);
    procedure SetNomeCliente(const Value: string);
  public
    constructor Create;
    destructor Destroy; override;
    
    procedure AdicionarItem(const AItem: IItemPedido);
    procedure RemoverItem(const AIdItem: Integer);
    procedure LimparItens;
    function CalcularTotal: Currency;
  end;

  // Implementação do Repository de Item do Pedido
  TItemPedidoRepository = class(TInterfacedObject, IItemPedidoRepository)
  private
    FConnection: IConnection;
  public
    constructor Create(AConnection: IConnection);
    destructor Destroy; override;
    
    function Inserir(const AItem: IItemPedido): Boolean;
    function Alterar(const AItem: IItemPedido): Boolean;
    function Excluir(const AIdItem: Integer): Boolean;
    function BuscarPorId(const AIdItem: Integer): IItemPedido;
    function BuscarPorPedido(const ANumeroPedido: Integer): TList<IItemPedido>;
  end;

  // Implementação do Repository de Pedido
  TPedidoRepository = class(TInterfacedObject, IPedidoRepository)
  private
    FConnection: IConnection;
    FItemRepository: IItemPedidoRepository;
  public
    constructor Create(AConnection: IConnection);
    destructor Destroy; override;
    
    function Inserir(const APedido: IPedido): Boolean;
    function Alterar(const APedido: IPedido): Boolean;
    function Excluir(const ANumeroPedido: Integer): Boolean;
    function BuscarPorNumero(const ANumeroPedido: Integer): IPedido;
    function BuscarPorCliente(const ACodigoCliente: Integer): TList<IPedido>;
    function BuscarPedidosPorPeriodo(const ADataInicio, ADataFim: TDate): TList<IPedido>;
    function BuscarPedidosPorClientePeriodo(const ACodigoCliente: Integer; const ADataInicio, ADataFim: TDate): TList<IPedido>;
    function ListarTodos: TList<IPedido>;
  end;

  // Implementação do Service de Pedido
  TPedidoService = class(TInterfacedObject, IPedidoService)
  private
    FRepository: IPedidoRepository;
  public
    constructor Create(ARepository: IPedidoRepository);
    destructor Destroy; override;
    
    function SalvarPedido(const APedido: IPedido): Boolean;
    function BuscarPedido(const ANumeroPedido: Integer): IPedido;
    function BuscarPedidosPorCliente(const ACodigoCliente: Integer): TList<IPedido>;
    function ListarPedidos: TList<IPedido>;
    function ExcluirPedido(const ANumeroPedido: Integer): Boolean;
    function ValidarPedido(const APedido: IPedido): string;
  end;

implementation

{ TItemPedido }

constructor TItemPedido.Create;
begin
  inherited Create;
  FIdItem := 0;
  FNumeroPedido := 0;
  FCodigoProduto := 0;
  FQuantidade := 0;
  FValorUnitario := 0;
  FDescricaoProduto := '';
end;

destructor TItemPedido.Destroy;
begin
  inherited Destroy;
end;

function TItemPedido.GetIdItem: Integer;
begin
  Result := FIdItem;
end;

function TItemPedido.GetNumeroPedido: Integer;
begin
  Result := FNumeroPedido;
end;

function TItemPedido.GetCodigoProduto: Integer;
begin
  Result := FCodigoProduto;
end;

function TItemPedido.GetQuantidade: Integer;
begin
  Result := FQuantidade;
end;

function TItemPedido.GetValorUnitario: Currency;
begin
  Result := FValorUnitario;
end;

function TItemPedido.GetTotalItem: Currency;
begin
  Result := FQuantidade * FValorUnitario;
end;

function TItemPedido.GetDescricaoProduto: string;
begin
  Result := FDescricaoProduto;
end;

procedure TItemPedido.SetIdItem(const Value: Integer);
begin
  FIdItem := Value;
end;

procedure TItemPedido.SetNumeroPedido(const Value: Integer);
begin
  FNumeroPedido := Value;
end;

procedure TItemPedido.SetCodigoProduto(const Value: Integer);
begin
  FCodigoProduto := Value;
end;

procedure TItemPedido.SetQuantidade(const Value: Integer);
begin
  FQuantidade := Value;
end;

procedure TItemPedido.SetValorUnitario(const Value: Currency);
begin
  FValorUnitario := Value;
end;

procedure TItemPedido.SetDescricaoProduto(const Value: string);
begin
  FDescricaoProduto := Value;
end;

{ TPedido }

constructor TPedido.Create;
begin
  inherited Create;
  FNumeroPedido := 0;
  FCodigoCliente := 0;
  FDataPedido := Date;
  FTotalPedido := 0;
  FNomeCliente := '';
  FItens := TList<IItemPedido>.Create;
end;

destructor TPedido.Destroy;
begin
  FItens.Free;
  inherited Destroy;
end;

function TPedido.GetNumeroPedido: Integer;
begin
  Result := FNumeroPedido;
end;

function TPedido.GetCodigoCliente: Integer;
begin
  Result := FCodigoCliente;
end;

function TPedido.GetDataPedido: TDate;
begin
  Result := FDataPedido;
end;

function TPedido.GetTotalPedido: Currency;
begin
  Result := FTotalPedido;
end;

function TPedido.GetNomeCliente: string;
begin
  Result := FNomeCliente;
end;

function TPedido.GetItens: TList<IItemPedido>;
begin
  Result := FItens;
end;

procedure TPedido.SetNumeroPedido(const Value: Integer);
begin
  FNumeroPedido := Value;
end;

procedure TPedido.SetCodigoCliente(const Value: Integer);
begin
  FCodigoCliente := Value;
end;

procedure TPedido.SetDataPedido(const Value: TDate);
begin
  FDataPedido := Value;
end;

procedure TPedido.SetTotalPedido(const Value: Currency);
begin
  FTotalPedido := Value;
end;

procedure TPedido.SetNomeCliente(const Value: string);
begin
  FNomeCliente := Value;
end;

procedure TPedido.AdicionarItem(const AItem: IItemPedido);
begin
  if Assigned(AItem) then
  begin
    AItem.NumeroPedido := FNumeroPedido;
    FItens.Add(AItem);
    FTotalPedido := CalcularTotal;
  end;
end;

procedure TPedido.RemoverItem(const AIdItem: Integer);
var
  I: Integer;
begin
  for I := FItens.Count - 1 downto 0 do
  begin
    if FItens[I].IdItem = AIdItem then
    begin
      FItens.Delete(I);
      Break;
    end;
  end;
  FTotalPedido := CalcularTotal;
end;

procedure TPedido.LimparItens;
begin
  FItens.Clear;
  FTotalPedido := 0;
end;

function TPedido.CalcularTotal: Currency;
var
  Item: IItemPedido;
begin
  Result := 0;
  for Item in FItens do
    Result := Result + Item.TotalItem;
end;

{ TItemPedidoRepository }

constructor TItemPedidoRepository.Create(AConnection: IConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

destructor TItemPedidoRepository.Destroy;
begin
  FConnection := nil;
  inherited Destroy;
end;

function TItemPedidoRepository.Inserir(const AItem: IItemPedido): Boolean;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := False;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'INSERT INTO item_pedido (numero_pedido, codigo_produto, quantidade, valor_unitario) ' +
           'VALUES (:numero_pedido, :codigo_produto, :quantidade, :valor_unitario)';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('numero_pedido').AsInteger := AItem.NumeroPedido;
      Query.ParamByName('codigo_produto').AsInteger := AItem.CodigoProduto;
      Query.ParamByName('quantidade').AsInteger := AItem.Quantidade;
      Query.ParamByName('valor_unitario').AsCurrency := AItem.ValorUnitario;
      Query.ExecSQL;
      Result := True;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao inserir item do pedido: ' + E.Message);
  end;
end;

function TItemPedidoRepository.Alterar(const AItem: IItemPedido): Boolean;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := False;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'UPDATE item_pedido SET numero_pedido = :numero_pedido, ' +
           'codigo_produto = :codigo_produto, quantidade = :quantidade, ' +
           'valor_unitario = :valor_unitario WHERE id_item = :id_item';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('id_item').AsInteger := AItem.IdItem;
      Query.ParamByName('numero_pedido').AsInteger := AItem.NumeroPedido;
      Query.ParamByName('codigo_produto').AsInteger := AItem.CodigoProduto;
      Query.ParamByName('quantidade').AsInteger := AItem.Quantidade;
      Query.ParamByName('valor_unitario').AsCurrency := AItem.ValorUnitario;
      Query.ExecSQL;
      Result := Query.RowsAffected > 0;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao alterar item do pedido: ' + E.Message);
  end;
end;

function TItemPedidoRepository.Excluir(const AIdItem: Integer): Boolean;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := False;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'DELETE FROM item_pedido WHERE id_item = :id_item';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('id_item').AsInteger := AIdItem;
      Query.ExecSQL;
      Result := Query.RowsAffected > 0;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao excluir item do pedido: ' + E.Message);
  end;
end;

function TItemPedidoRepository.BuscarPorId(const AIdItem: Integer): IItemPedido;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := nil;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT ip.id_item, ip.numero_pedido, ip.codigo_produto, ' +
           'ip.quantidade, ip.valor_unitario, p.descricao ' +
           'FROM item_pedido ip ' +
           'LEFT JOIN produtos p ON ip.codigo_produto = p.codigo ' +
           'WHERE ip.id_item = :id_item';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('id_item').AsInteger := AIdItem;
      Query.Open;
      
      if not Query.IsEmpty then
      begin
        Result := TItemPedido.Create;
        Result.IdItem := Query.FieldByName('id_item').AsInteger;
        Result.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
        Result.CodigoProduto := Query.FieldByName('codigo_produto').AsInteger;
        Result.Quantidade := Query.FieldByName('quantidade').AsInteger;
        Result.ValorUnitario := Query.FieldByName('valor_unitario').AsCurrency;
        Result.DescricaoProduto := Query.FieldByName('descricao').AsString;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar item do pedido por ID: ' + E.Message);
  end;
end;

function TItemPedidoRepository.BuscarPorPedido(const ANumeroPedido: Integer): TList<IItemPedido>;
var
  SQL: string;
  Query: TFDQuery;
  Item: IItemPedido;
begin
  Result := TList<IItemPedido>.Create;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT ip.id_item, ip.numero_pedido, ip.codigo_produto, ' +
           'ip.quantidade, ip.valor_unitario, p.descricao ' +
           'FROM item_pedido ip ' +
           'LEFT JOIN produtos p ON ip.codigo_produto = p.codigo ' +
           'WHERE ip.numero_pedido = :numero_pedido ' +
           'ORDER BY ip.id_item';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
      Query.Open;
      
      while not Query.Eof do
      begin
        Item := TItemPedido.Create;
        Item.IdItem := Query.FieldByName('id_item').AsInteger;
        Item.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
        Item.CodigoProduto := Query.FieldByName('codigo_produto').AsInteger;
        Item.Quantidade := Query.FieldByName('quantidade').AsInteger;
        Item.ValorUnitario := Query.FieldByName('valor_unitario').AsCurrency;
        Item.DescricaoProduto := Query.FieldByName('descricao').AsString;
        Result.Add(Item);
        Query.Next;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
    begin
      Result.Free;
      raise Exception.Create('Erro ao buscar itens do pedido: ' + E.Message);
    end;
  end;
end;

{ TPedidoRepository }

constructor TPedidoRepository.Create(AConnection: IConnection);
begin
  inherited Create;
  FConnection := AConnection;
  FItemRepository := TItemPedidoRepository.Create(AConnection);
end;

destructor TPedidoRepository.Destroy;
begin
  FConnection := nil;
  FItemRepository := nil;
  inherited Destroy;
end;

function TPedidoRepository.Inserir(const APedido: IPedido): Boolean;
var
  SQL: string;
  Query: TFDQuery;
  Item: IItemPedido;
begin
  Result := False;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    FConnection.StartTransaction;
    try
      SQL := 'INSERT INTO pedido (codigo_cliente, data_pedido, total_pedido) ' +
             'VALUES (:codigo_cliente, :data_pedido, :total_pedido)';

      Query := FConnection.GetQuery;
      try
        Query.SQL.Text := SQL;
        Query.ParamByName('codigo_cliente').AsInteger := APedido.CodigoCliente;
        Query.ParamByName('data_pedido').AsDate := APedido.DataPedido;
        Query.ParamByName('total_pedido').AsCurrency := APedido.TotalPedido;
        Query.ExecSQL;
        
        Query.SQL.Text := 'SELECT last_insert_rowid() as numero_pedido';
        Query.Open;
        APedido.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
      finally
        Query.Free;
      end;

      for Item in APedido.Itens do
      begin
        Item.NumeroPedido := APedido.NumeroPedido;
        if not FItemRepository.Inserir(Item) then
          raise Exception.Create('Erro ao inserir item do pedido');
      end;

      FConnection.Commit;
      Result := True;
    except
      FConnection.Rollback;
      raise;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao inserir pedido: ' + E.Message);
  end;
end;

function TPedidoRepository.Alterar(const APedido: IPedido): Boolean;
var
  SQL: string;
  Query: TFDQuery;
  Item: IItemPedido;
begin
  Result := False;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    FConnection.StartTransaction;
    try
      SQL := 'UPDATE pedido SET codigo_cliente = :codigo_cliente, ' +
             'data_pedido = :data_pedido, total_pedido = :total_pedido ' +
             'WHERE numero_pedido = :numero_pedido';

      Query := FConnection.GetQuery;
      try
        Query.SQL.Text := SQL;
        Query.ParamByName('numero_pedido').AsInteger := APedido.NumeroPedido;
        Query.ParamByName('codigo_cliente').AsInteger := APedido.CodigoCliente;
        Query.ParamByName('data_pedido').AsDate := APedido.DataPedido;
        Query.ParamByName('total_pedido').AsCurrency := APedido.TotalPedido;
        Query.ExecSQL;
      finally
        Query.Free;
      end;

      SQL := 'DELETE FROM item_pedido WHERE numero_pedido = :numero_pedido';
      Query := FConnection.GetQuery;
      try
        Query.SQL.Text := SQL;
        Query.ParamByName('numero_pedido').AsInteger := APedido.NumeroPedido;
        Query.ExecSQL;
      finally
        Query.Free;
      end;

      for Item in APedido.Itens do
      begin
        Item.NumeroPedido := APedido.NumeroPedido;
        if not FItemRepository.Inserir(Item) then
          raise Exception.Create('Erro ao inserir item do pedido');
      end;

      FConnection.Commit;
      Result := True;
    except
      FConnection.Rollback;
      raise;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao alterar pedido: ' + E.Message);
  end;
end;

function TPedidoRepository.Excluir(const ANumeroPedido: Integer): Boolean;
var
  SQL: string;
  Query: TFDQuery;
begin
  Result := False;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    FConnection.StartTransaction;
    try
      SQL := 'DELETE FROM item_pedido WHERE numero_pedido = :numero_pedido';
      Query := FConnection.GetQuery;
      try
        Query.SQL.Text := SQL;
        Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
        Query.ExecSQL;
      finally
        Query.Free;
      end;

      SQL := 'DELETE FROM pedido WHERE numero_pedido = :numero_pedido';
      Query := FConnection.GetQuery;
      try
        Query.SQL.Text := SQL;
        Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
        Query.ExecSQL;
        Result := Query.RowsAffected > 0;
      finally
        Query.Free;
      end;

      FConnection.Commit;
    except
      FConnection.Rollback;
      raise;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao excluir pedido: ' + E.Message);
  end;
end;

function TPedidoRepository.BuscarPorNumero(const ANumeroPedido: Integer): IPedido;
var
  SQL: string;
  Query: TFDQuery;
  Itens: TList<IItemPedido>;
  Item: IItemPedido;
begin
  Result := nil;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT p.numero_pedido, p.codigo_cliente, p.data_pedido, ' +
           'p.total_pedido, c.nome ' +
           'FROM pedido p ' +
           'LEFT JOIN cliente c ON p.codigo_cliente = c.codigo ' +
           'WHERE p.numero_pedido = :numero_pedido';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('numero_pedido').AsInteger := ANumeroPedido;
      Query.Open;

      if not Query.IsEmpty then
      begin
        Result := TPedido.Create;
        Result.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
        Result.CodigoCliente := Query.FieldByName('codigo_cliente').AsInteger;
        Result.DataPedido := Query.FieldByName('data_pedido').AsDateTime;
        Result.TotalPedido := Query.FieldByName('total_pedido').AsCurrency;
        Result.NomeCliente := Query.FieldByName('nome').AsString;

        Itens := FItemRepository.BuscarPorPedido(ANumeroPedido);
        try
          for Item in Itens do
            Result.AdicionarItem(Item);
        finally
          Itens.Free;
        end;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar pedido por número: ' + E.Message);
  end;
end;

function TPedidoRepository.BuscarPorCliente(const ACodigoCliente: Integer): TList<IPedido>;
var
  SQL: string;
  Query: TFDQuery;
  Pedido: IPedido;
begin
  Result := TList<IPedido>.Create;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT p.numero_pedido, p.codigo_cliente, p.data_pedido, ' +
           'p.total_pedido, c.nome ' +
           'FROM pedido p ' +
           'LEFT JOIN cliente c ON p.codigo_cliente = c.codigo ' +
           'WHERE p.codigo_cliente = :codigo_cliente ' +
           'ORDER BY p.numero_pedido DESC';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('codigo_cliente').AsInteger := ACodigoCliente;
      Query.Open;

      while not Query.Eof do
      begin
        Pedido := TPedido.Create;
        Pedido.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
        Pedido.CodigoCliente := Query.FieldByName('codigo_cliente').AsInteger;
        Pedido.DataPedido := Query.FieldByName('data_pedido').AsDateTime;
        Pedido.TotalPedido := Query.FieldByName('total_pedido').AsCurrency;
        Pedido.NomeCliente := Query.FieldByName('nome').AsString;
        Result.Add(Pedido);
        Query.Next;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
    begin
      Result.Free;
      raise Exception.Create('Erro ao buscar pedidos por cliente: ' + E.Message);
    end;
  end;
end;

function TPedidoRepository.ListarTodos: TList<IPedido>;
var
  SQL: string;
  Query: TFDQuery;
  Pedido: IPedido;
begin
  Result := TList<IPedido>.Create;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT p.numero_pedido, p.codigo_cliente, p.data_pedido, ' +
           'p.total_pedido, c.nome ' +
           'FROM pedido p ' +
           'LEFT JOIN cliente c ON p.codigo_cliente = c.codigo ' +
           'ORDER BY p.numero_pedido DESC';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.Open;

      while not Query.Eof do
      begin
        Pedido := TPedido.Create;
        Pedido.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
        Pedido.CodigoCliente := Query.FieldByName('codigo_cliente').AsInteger;
        Pedido.DataPedido := Query.FieldByName('data_pedido').AsDateTime;
        Pedido.TotalPedido := Query.FieldByName('total_pedido').AsCurrency;
        Pedido.NomeCliente := Query.FieldByName('nome').AsString;
        Result.Add(Pedido);
        Query.Next;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
    begin
      Result.Free;
      raise Exception.Create('Erro ao listar pedidos: ' + E.Message);
    end;
  end;
end;

function TPedidoRepository.BuscarPedidosPorPeriodo(const ADataInicio, ADataFim: TDate): TList<IPedido>;
var
  SQL: string;
  Query: TFDQuery;
  Pedido: IPedido;
begin
  Result := TList<IPedido>.Create;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT p.numero_pedido, p.codigo_cliente, p.data_pedido, ' +
           'p.total_pedido, c.nome ' +
           'FROM pedido p ' +
           'LEFT JOIN cliente c ON p.codigo_cliente = c.codigo ' +
           'WHERE p.data_pedido BETWEEN :data_inicio AND :data_fim ' +
           'ORDER BY p.numero_pedido DESC';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('data_inicio').AsDate := ADataInicio;
      Query.ParamByName('data_fim').AsDate := ADataFim;
      Query.Open;

      while not Query.Eof do
      begin
        Pedido := TPedido.Create;
        Pedido.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
        Pedido.CodigoCliente := Query.FieldByName('codigo_cliente').AsInteger;
        Pedido.DataPedido := Query.FieldByName('data_pedido').AsDateTime;
        Pedido.TotalPedido := Query.FieldByName('total_pedido').AsCurrency;
        Pedido.NomeCliente := Query.FieldByName('nome').AsString;
        Result.Add(Pedido);
        Query.Next;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
    begin
      Result.Free;
      raise Exception.Create('Erro ao buscar pedidos por período: ' + E.Message);
    end;
  end;
end;

function TPedidoRepository.BuscarPedidosPorClientePeriodo(const ACodigoCliente: Integer; const ADataInicio, ADataFim: TDate): TList<IPedido>;
var
  SQL: string;
  Query: TFDQuery;
  Pedido: IPedido;
begin
  Result := TList<IPedido>.Create;
  try
    if not FConnection.IsConnected then
      FConnection.Connect;

    SQL := 'SELECT p.numero_pedido, p.codigo_cliente, p.data_pedido, ' +
           'p.total_pedido, c.nome ' +
           'FROM pedido p ' +
           'LEFT JOIN cliente c ON p.codigo_cliente = c.codigo ' +
           'WHERE p.codigo_cliente = :codigo_cliente ' +
           'AND p.data_pedido BETWEEN :data_inicio AND :data_fim ' +
           'ORDER BY p.numero_pedido DESC';

    try
      Query := FConnection.GetQuery;
      Query.SQL.Text := SQL;
      Query.ParamByName('codigo_cliente').AsInteger := ACodigoCliente;
      Query.ParamByName('data_inicio').AsDate := ADataInicio;
      Query.ParamByName('data_fim').AsDate := ADataFim;
      Query.Open;

      while not Query.Eof do
      begin
        Pedido := TPedido.Create;
        Pedido.NumeroPedido := Query.FieldByName('numero_pedido').AsInteger;
        Pedido.CodigoCliente := Query.FieldByName('codigo_cliente').AsInteger;
        Pedido.DataPedido := Query.FieldByName('data_pedido').AsDateTime;
        Pedido.TotalPedido := Query.FieldByName('total_pedido').AsCurrency;
        Pedido.NomeCliente := Query.FieldByName('nome').AsString;
        Result.Add(Pedido);
        Query.Next;
      end;
    finally
      Query.Free;
    end;
  except
    on E: Exception do
    begin
      Result.Free;
      raise Exception.Create('Erro ao buscar pedidos por cliente e período: ' + E.Message);
    end;
  end;
end;

{ TPedidoService }

constructor TPedidoService.Create(ARepository: IPedidoRepository);
begin
  inherited Create;
  FRepository := ARepository;
end;

destructor TPedidoService.Destroy;
begin
  FRepository := nil;
  inherited Destroy;
end;

function TPedidoService.SalvarPedido(const APedido: IPedido): Boolean;
var
  MsgValidacao: string;
begin
  Result := False;
  try
    MsgValidacao := ValidarPedido(APedido);
    if MsgValidacao <> '' then
      raise Exception.Create(MsgValidacao);

    if APedido.NumeroPedido = 0 then
      Result := FRepository.Inserir(APedido)
    else
      Result := FRepository.Alterar(APedido);
  except
    on E: Exception do
      raise Exception.Create('Erro ao salvar pedido: ' + E.Message);
  end;
end;

function TPedidoService.BuscarPedido(const ANumeroPedido: Integer): IPedido;
begin
  try
    Result := FRepository.BuscarPorNumero(ANumeroPedido);
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar pedido: ' + E.Message);
  end;
end;

function TPedidoService.BuscarPedidosPorCliente(const ACodigoCliente: Integer): TList<IPedido>;
begin
  try
    Result := FRepository.BuscarPorCliente(ACodigoCliente);
  except
    on E: Exception do
      raise Exception.Create('Erro ao buscar pedidos por cliente: ' + E.Message);
  end;
end;

function TPedidoService.ListarPedidos: TList<IPedido>;
begin
  try
    Result := FRepository.ListarTodos;
  except
    on E: Exception do
      raise Exception.Create('Erro ao listar pedidos: ' + E.Message);
  end;
end;

function TPedidoService.ExcluirPedido(const ANumeroPedido: Integer): Boolean;
begin
  try
    Result := FRepository.Excluir(ANumeroPedido);
  except
    on E: Exception do
      raise Exception.Create('Erro ao excluir pedido: ' + E.Message);
  end;
end;

function TPedidoService.ValidarPedido(const APedido: IPedido): string;
begin
  Result := '';

  if APedido.CodigoCliente <= 0 then
    Result := 'Código do cliente deve ser informado';
    
  if APedido.Itens.Count = 0 then
  begin
    if Result <> '' then
      Result := Result + #13#10;
    Result := Result + 'Pedido deve ter pelo menos um item';
  end;
end;

end.