unit Controller.Produto;

interface

uses
  Model.Interfaces,
  Model.Produto,
  Model.Connection,
  System.Generics.Collections,
  System.SysUtils,
  System.UITypes,
  Vcl.Dialogs,
  Vcl.Controls;

type
  TProdutoController = class
  private
    FProdutoService: IProdutoService;
    FProdutoRepository: IProdutoRepository;
    FConnection: IConnection;
    
    procedure InicializarDependencias;
  public
    constructor Create;
    destructor Destroy; override;
    
    // Métodos para operações CRUD
    function NovoProduto: IProduto;
    function SalvarProduto(const AProduto: IProduto): Boolean;
    function ExcluirProduto(const ACodigo: Integer): Boolean;
    function BuscarProdutoPorCodigo(const ACodigo: Integer): IProduto;
    function BuscarProdutosPorDescricao(const ADescricao: string): TList<IProduto>;
    function ListarTodosProdutos: TList<IProduto>;
    function ValidarProduto(const AProduto: IProduto): string;
    function ProdutoExiste(const ACodigo: Integer): Boolean;
    
    // Métodos para interface com a View
    procedure ExibirMensagem(const AMensagem: string);
    procedure ExibirErro(const AErro: string);
    function ConfirmarExclusao(const ADescricaoProduto: string): Boolean;
    
    // Propriedades
    property ProdutoService: IProdutoService read FProdutoService;
  end;

implementation

{ TProdutoController }

constructor TProdutoController.Create;
begin
  inherited Create;
  InicializarDependencias;
end;

destructor TProdutoController.Destroy;
begin
  FProdutoService := nil;
  FProdutoRepository := nil;
  FConnection := nil;
  inherited Destroy;
end;

function TProdutoController.BuscarProdutoPorCodigo(const ACodigo: Integer): IProduto;
begin
  Result := nil;
  try
    if ACodigo <= 0 then
    begin
      ExibirErro('Código do produto deve ser maior que zero');
      Exit;
    end;
    
    Result := FProdutoService.BuscarProduto(ACodigo);
    
    if Result = nil then
    begin
      ExibirMensagem('Produto não encontrado');
    end;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao buscar produto: ' + E.Message);
      Result := nil;
    end;
  end;
end;

function TProdutoController.BuscarProdutosPorDescricao(const ADescricao: string): TList<IProduto>;
begin
  Result := nil;
  try
    if Trim(ADescricao) = '' then
    begin
      ExibirErro('Descrição não pode estar vazia para busca');
      Exit;
    end;
    
    Result := FProdutoService.BuscarProdutosPorDescricao(ADescricao);
    
    if (Result = nil) or (Result.Count = 0) then
    begin
      ExibirMensagem('Nenhum produto encontrado com a descrição informada');
    end;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao buscar produtos por descrição: ' + E.Message);
      if Result <> nil then
      begin
        Result.Free;
        Result := nil;
      end;
    end;
  end;
end;

function TProdutoController.ProdutoExiste(const ACodigo: Integer): Boolean;
begin
  Result := False;
  try
    if ACodigo <= 0 then
      Exit;
      
    Result := FProdutoRepository.Existe(ACodigo);
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao verificar existência do produto: ' + E.Message);
      Result := False;
    end;
  end;
end;

function TProdutoController.ConfirmarExclusao(const ADescricaoProduto: string): Boolean;
var
  Mensagem: string;
begin
  Mensagem := Format('Deseja realmente excluir o produto "%s"?', [ADescricaoProduto]);
  Result := MessageDlg(Mensagem, mtConfirmation, [mbYes, mbNo], 0) = mrYes;
end;

function TProdutoController.ExcluirProduto(const ACodigo: Integer): Boolean;
var
  Produto: IProduto;
begin
  Result := False;
  try
    if ACodigo <= 0 then
    begin
      ExibirErro('Código do produto deve ser maior que zero');
      Exit;
    end;
    
    Produto := BuscarProdutoPorCodigo(ACodigo);
    if Produto = nil then
    begin
      ExibirErro('Produto não encontrado');
      Exit;
    end;

    if not ConfirmarExclusao(Produto.Descricao) then
    begin
      ExibirMensagem('Exclusão cancelada pelo usuário');
      Exit;
    end;

    Result := FProdutoService.ExcluirProduto(ACodigo);

    if Result then
    begin
      ExibirMensagem('Produto excluído com sucesso');
    end
    else
    begin
      ExibirErro('Falha ao excluir produto');
    end;
  except
    on E: Exception do
    begin
      if Pos('FOREIGN KEY constraint failed', E.Message) > 0 then
        ExibirErro('Existem registros relacionados a ele em outras tabelas do sistema.')
      else
        ExibirErro('Erro ao excluir produto: ' + E.Message);
      Result := False;
    end;
  end;
end;

procedure TProdutoController.ExibirErro(const AErro: string);
begin
  MessageDlg(AErro, mtError, [mbOK], 0);
end;

procedure TProdutoController.ExibirMensagem(const AMensagem: string);
begin
  MessageDlg(AMensagem, mtInformation, [mbOK], 0);
end;

procedure TProdutoController.InicializarDependencias;
begin
  try
    if not Assigned(dmConnection) then
      raise Exception.Create('DataModule de conexão não foi inicializado');

    FConnection := dmConnection;

    if not Assigned(FConnection) then
      raise Exception.Create('Não foi possível obter a conexão com o banco de dados');

    FProdutoRepository := TProdutoRepository.Create(FConnection);
    FProdutoService    := TProdutoService.Create(FProdutoRepository);
  except
    on E: Exception do
      raise Exception.Create('Erro ao inicializar dependências do controller: ' + E.Message);
  end;
end;

function TProdutoController.ListarTodosProdutos: TList<IProduto>;
begin
  Result := nil;
  try
    Result := FProdutoService.ListarProdutos;

    if (Result = nil) or (Result.Count = 0) then
    begin
      ExibirMensagem('Nenhum produto cadastrado');
    end;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao listar produtos: ' + E.Message);
      if Result <> nil then
      begin
        Result.Free;
        Result := nil;
      end;
    end;
  end;
end;

function TProdutoController.NovoProduto: IProduto;
begin
  try
    Result := FProdutoService.CriarProduto;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao criar novo produto: ' + E.Message);
      Result := nil;
    end;
  end;
end;

function TProdutoController.SalvarProduto(const AProduto: IProduto): Boolean;
var
  MsgValidacao: string;
  ProdutoExistente: IProduto;
  Operacao: string;
begin
  Result := False;
  try
    if AProduto = nil then
    begin
      ExibirErro('Produto não pode ser nulo');
      Exit;
    end;

    MsgValidacao := ValidarProduto(AProduto);
    if MsgValidacao <> '' then
    begin
      ExibirErro(MsgValidacao);
      Exit;
    end;

    ProdutoExistente := FProdutoService.BuscarProduto(AProduto.Codigo);
    if ProdutoExistente <> nil then
      Operacao := 'alterado'
    else
      Operacao := 'incluído';

    Result := FProdutoService.SalvarProduto(AProduto);

    if Result then
    begin
      ExibirMensagem(Format('Produto %s com sucesso', [Operacao]));
    end
    else
    begin
      ExibirErro('Falha ao salvar produto');
    end;
  except
    on E: Exception do
    begin
      ExibirErro('Erro ao salvar produto: ' + E.Message);
      Result := False;
    end;
  end;
end;

function TProdutoController.ValidarProduto(const AProduto: IProduto): string;
begin
  try
    Result := FProdutoService.ValidarProduto(AProduto);
  except
    on E: Exception do
    begin
      Result := 'Erro na validação: ' + E.Message;
    end;
  end;
end;

end.