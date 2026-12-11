CREATE TABLE cliente (
    id INT,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL,
    telefone VARCHAR(15) NOT NULL,
    email VARCHAR(100),
    cidade VARCHAR(60) NOT NULL,
    CONSTRAINT pk_cliente PRIMARY KEY (id),
    CONSTRAINT uq_cliente_cpf UNIQUE (cpf)
);

CREATE TABLE modelo (
    id INT,
    nome VARCHAR(50) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    CONSTRAINT pk_modelo PRIMARY KEY (id),
    CONSTRAINT uq_modelo_nome UNIQUE (nome)
);

CREATE TABLE veiculo (
    id INT,
    placa CHAR(7) NOT NULL,
    ano INT NOT NULL,
    cor VARCHAR(20) NOT NULL,
    cliente_id INT NOT NULL,
    modelo_id INT NOT NULL,
    CONSTRAINT pk_veiculo PRIMARY KEY (id),
    CONSTRAINT uq_veiculo_placa UNIQUE (placa),
    CONSTRAINT fk_veiculo_cliente FOREIGN KEY (cliente_id) REFERENCES cliente(id),
    CONSTRAINT fk_veiculo_modelo FOREIGN KEY (modelo_id) REFERENCES modelo(id),
    CONSTRAINT ck_veiculo_ano CHECK (ano >= 1950)
);

CREATE TABLE mecanico (
    id INT,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL,
    telefone VARCHAR(15) NOT NULL,
    data_admissao DATE NOT NULL,
    supervisor_id INT,
    CONSTRAINT pk_mecanico PRIMARY KEY (id),
    CONSTRAINT uq_mecanico_cpf UNIQUE (cpf),
    CONSTRAINT fk_mecanico_supervisor FOREIGN KEY (supervisor_id) REFERENCES mecanico(id),
    CONSTRAINT ck_mecanico_supervisor CHECK (supervisor_id <> id)
);

CREATE TABLE ordem_servico (
    id INT,
    data_abertura DATE NOT NULL,
    data_conclusao DATE,
    quilometragem INT NOT NULL,
    problema VARCHAR(200) NOT NULL,
    status VARCHAR(20) NOT NULL,
    veiculo_id INT NOT NULL,
    mecanico_id INT,
    CONSTRAINT pk_ordem_servico PRIMARY KEY (id),
    CONSTRAINT fk_ordem_veiculo FOREIGN KEY (veiculo_id) REFERENCES veiculo(id),
    CONSTRAINT fk_ordem_mecanico FOREIGN KEY (mecanico_id) REFERENCES mecanico(id),
    CONSTRAINT ck_ordem_km CHECK (quilometragem >= 0),
    CONSTRAINT ck_ordem_status CHECK (status IN ('ABERTA', 'EM ANDAMENTO', 'CONCLUIDA', 'CANCELADA')),
    CONSTRAINT ck_ordem_mecanico CHECK (status IN ('ABERTA', 'CANCELADA') OR mecanico_id IS NOT NULL),
    CONSTRAINT ck_ordem_conclusao CHECK ((status = 'CONCLUIDA') = (data_conclusao IS NOT NULL)),
    CONSTRAINT ck_ordem_datas CHECK (data_conclusao >= data_abertura)
);

CREATE UNIQUE INDEX uq_ordem_veiculo_em_aberto
    ON ordem_servico (veiculo_id)
    WHERE status IN ('ABERTA', 'EM ANDAMENTO');

CREATE TABLE peca (
    id INT,
    nome VARCHAR(80) NOT NULL,
    preco_venda DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL,
    CONSTRAINT pk_peca PRIMARY KEY (id),
    CONSTRAINT uq_peca_nome UNIQUE (nome),
    CONSTRAINT ck_peca_preco CHECK (preco_venda > 0),
    CONSTRAINT ck_peca_estoque CHECK (estoque >= 0)
);

CREATE TABLE servico (
    id INT,
    nome VARCHAR(80) NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_servico PRIMARY KEY (id),
    CONSTRAINT uq_servico_nome UNIQUE (nome),
    CONSTRAINT ck_servico_valor CHECK (valor > 0)
);

CREATE TABLE peca_usada (
    ordem_id INT,
    peca_id INT,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_peca_usada PRIMARY KEY (ordem_id, peca_id),
    CONSTRAINT fk_peca_usada_ordem FOREIGN KEY (ordem_id) REFERENCES ordem_servico(id),
    CONSTRAINT fk_peca_usada_peca FOREIGN KEY (peca_id) REFERENCES peca(id),
    CONSTRAINT ck_peca_usada_quantidade CHECK (quantidade > 0),
    CONSTRAINT ck_peca_usada_preco CHECK (preco_unitario > 0)
);

CREATE TABLE servico_executado (
    ordem_id INT,
    servico_id INT,
    valor_cobrado DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_servico_executado PRIMARY KEY (ordem_id, servico_id),
    CONSTRAINT fk_servico_executado_ordem FOREIGN KEY (ordem_id) REFERENCES ordem_servico(id),
    CONSTRAINT fk_servico_executado_servico FOREIGN KEY (servico_id) REFERENCES servico(id),
    CONSTRAINT ck_servico_executado_valor CHECK (valor_cobrado > 0)
);
