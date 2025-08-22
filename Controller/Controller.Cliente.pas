unit Controller.Cliente;

interface

uses
  Model.Interfaces,
  Model.Cliente,
  Model.Connection,
  System.Generics.Collections,
  System.SysUtils,
  System.UITypes,
  Vcl.Dialogs,
  Vcl.Controls;

type
  TClienteController = class
  private
    FClienteService: IClienteService;
    FClienteRepository: IClienteRepository;
    FConnection: IConnection;
    
    procedure InicializarDependencias;
  public
    constructor Create;
    destructor Destroy; override;
    
    // Métodos para operações CRUD
    function NovoCliente: ICliente;
    function SalvarCliente(const ACliente: ICliente): Boolean;
    function ExcluirCliente(const ACodigo: Integer): Boolean;
    function BuscarClientePorCodigo(const ACodigo: Integer): ICliente;
    function BuscarClientesPorNome(const ANome: string): TList<ICliente>;
    function ListarTodosClientes: TList<ICliente>;
    function ValidarCliente(const ACliente: ICliente): string;
    function ClienteExiste(const ACodigo: Integer): Boolean;
    
    // Métodos para interface com a View
    procedure ExibirMensagem(const AMensagem: string);
    procedure ExibirErro(const AErro: string);
    function ConfirmarExclusao(const ANomeCliente: string): Boolean;

    // Propriedades
    property ClienteService: IClienteService read FClienteService;
  end;

implementation

{ TClienteController }

constructor TClienteController.Create;
begin
  inherited Create;
  InicializarDependencias;
end;

destructor TClienteController.Destroy;
begin
  FClienteService := nil;
  FClienteRepository := nil;
  FConnection := nil;
  inherited Destroy;
end;

function TClienteController.BuscarClientePorCodigo(const ACodigo: Integer): ICliente;
begin
  Result := nil;
  try
    if ACodigo <= 0 then
    begin
      ExibirErro('Código do cliente deve ser maior que zero');
      Exit;
    end;

    Result := FClienteService.BuscarCliente(ACodigo);

    if Result = nil then
    begin
      ExibirMensagem('Cliente não encontrado');
    end;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao buscar cliente: ' + E.Message);
      Result := nil;
    end;
  end;
end;

function TClienteController.BuscarClientesPorNome(const ANome: string): TList<ICliente>;
begin
  Result := nil;
  try
    if Trim(ANome) = '' then
    begin
      ExibirErro('Nome não pode estar vazio para busca');
      Exit;
    end;

    Result := FClienteService.BuscarClientesPorNome(ANome);

    if (Result = nil) or (Result.Count = 0) then
    begin
      ExibirMensagem('Nenhum cliente encontrado com o nome informado');
    end;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao buscar clientes por nome: ' + E.Message);
      if Result <> nil then
      begin
        Result.Free;
        Result := nil;
      end;
    end;
  end;
end;

function TClienteController.ClienteExiste(const ACodigo: Integer): Boolean;
begin
  Result := False;
  try
    if ACodigo <= 0 then
      Exit;

    Result := FClienteRepository.Existe(ACodigo);
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao verificar existência do cliente: ' + E.Message);
      Result := False;
    end;
  end;
end;

function TClienteController.ConfirmarExclusao(const ANomeCliente: string): Boolean;
var
  Mensagem: string;
begin
  Mensagem := Format('Deseja realmente excluir o cliente "%s"?', [ANomeCliente]);
  Result := MessageDlg(Mensagem, mtConfirmation, [mbYes, mbNo], 0) = mrYes;
end;

function TClienteController.ExcluirCliente(const ACodigo: Integer): Boolean;
var
  Cliente: ICliente;
begin
  Result := False;
  try
    if ACodigo <= 0 then
    begin
      ExibirErro('Código do cliente deve ser maior que zero');
      Exit;
    end;

    Cliente := BuscarClientePorCodigo(ACodigo);
    if Cliente = nil then
    begin
      ExibirErro('Cliente não encontrado');
      Exit;
    end;

    if not ConfirmarExclusao(Cliente.Nome) then
    begin
      ExibirMensagem('Exclusão cancelada pelo usuário');
      Exit;
    end;

    Result := FClienteService.ExcluirCliente(ACodigo);

    if Result then
    begin
      ExibirMensagem('Cliente excluído com sucesso');
    end
    else
    begin
      ExibirErro('Falha ao excluir cliente');
    end;
  except
    on E: Exception do
    begin
      if Pos('FOREIGN KEY constraint failed', E.Message) > 0 then
        ExibirErro('Não é possível excluir este cliente pois existem registros relacionados a ele em outras tabelas do sistema.')
      else
        ExibirErro('Erro ao excluir cliente: ' + E.Message);
      Result := False;
    end;
  end;
end;

procedure TClienteController.ExibirErro(const AErro: string);
begin
  MessageDlg(AErro, mtError, [mbOK], 0);
end;

procedure TClienteController.ExibirMensagem(const AMensagem: string);
begin
  MessageDlg(AMensagem, mtInformation, [mbOK], 0);
end;

procedure TClienteController.InicializarDependencias;
begin
  try
    FConnection := dmConnection as IConnection;
    FClienteRepository := TClienteRepository.Create(FConnection);
    FClienteService := TClienteService.Create(FClienteRepository);
  except
    on E: Exception do
      raise Exception.Create('Erro ao inicializar dependências do controller: ' + E.Message);
  end;
end;

function TClienteController.ListarTodosClientes: TList<ICliente>;
begin
  Result := nil;
  try
    Result := FClienteService.ListarClientes;

    if (Result = nil) or (Result.Count = 0) then
    begin
      ExibirMensagem('Nenhum cliente cadastrado');
    end;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao listar clientes: ' + E.Message);
      if Result <> nil then
      begin
        Result.Free;
        Result := nil;
      end;
    end;
  end;
end;

function TClienteController.NovoCliente: ICliente;
begin
  try
    Result := FClienteService.CriarCliente;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao criar novo cliente: ' + E.Message);
      Result := nil;
    end;
  end;
end;

function TClienteController.SalvarCliente(const ACliente: ICliente): Boolean;
var
  MsgValidacao: string;
  ClienteExistente: ICliente;
  Operacao: string;
begin
  Result := False;
  try
    if ACliente = nil then
    begin
      ExibirErro('Cliente não pode ser nulo');
      Exit;
    end;

    MsgValidacao := ValidarCliente(ACliente);
    if MsgValidacao <> '' then
    begin
      ExibirErro(MsgValidacao);
      Exit;
    end;

    ClienteExistente := FClienteService.BuscarCliente(ACliente.Codigo);
    if ClienteExistente <> nil then
      Operacao := 'alterado'
    else
      Operacao := 'incluIdo';
    
    Result := FClienteService.SalvarCliente(ACliente);
    
    if Result then
    begin
      ExibirMensagem(Format('Cliente %s com sucesso', [Operacao]));
    end
    else
    begin
      ExibirErro('Falha ao salvar cliente');
    end;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao salvar cliente: ' + E.Message);
      Result := False;
    end;
  end;
end;

function TClienteController.ValidarCliente(const ACliente: ICliente): string;
begin
  try
    Result := FClienteService.ValidarCliente(ACliente);
  except
    on E: Exception do
    begin
      Result := 'Erro na validação: ' + E.Message;
    end;
  end;
end;

end.