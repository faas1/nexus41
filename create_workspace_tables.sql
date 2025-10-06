-- Tabelas para persistência do Workspace no Supabase
-- ExecutiveAI Pro - Workspace Data Storage

-- Tabela de Pages (Notion-style pages)
CREATE TABLE IF NOT EXISTS workspace_pages (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  client_id TEXT NOT NULL,
  title TEXT NOT NULL,
  icon TEXT,
  parent_id TEXT,
  blocks JSONB NOT NULL DEFAULT '[]',
  databases JSONB NOT NULL DEFAULT '[]',
  created_at BIGINT NOT NULL DEFAULT EXTRACT(EPOCH FROM NOW()) * 1000,
  updated_at BIGINT NOT NULL DEFAULT EXTRACT(EPOCH FROM NOW()) * 1000,
  FOREIGN KEY (parent_id) REFERENCES workspace_pages(id) ON DELETE CASCADE
);

-- Tabela de Boards (Kanban boards)
CREATE TABLE IF NOT EXISTS workspace_boards (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  client_id TEXT NOT NULL,
  title TEXT NOT NULL,
  color TEXT,
  lists JSONB NOT NULL DEFAULT '[]',
  cards JSONB NOT NULL DEFAULT '[]',
  labels JSONB NOT NULL DEFAULT '[]',
  members JSONB NOT NULL DEFAULT '[]',
  settings JSONB NOT NULL DEFAULT '{}',
  created_at BIGINT NOT NULL DEFAULT EXTRACT(EPOCH FROM NOW()) * 1000,
  updated_at BIGINT NOT NULL DEFAULT EXTRACT(EPOCH FROM NOW()) * 1000
);

-- Tabela de Databases (Notion-style databases)
CREATE TABLE IF NOT EXISTS workspace_databases (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  client_id TEXT NOT NULL,
  page_id TEXT,
  title TEXT NOT NULL,
  icon TEXT,
  view_type TEXT NOT NULL,
  columns JSONB NOT NULL DEFAULT '[]',
  rows JSONB NOT NULL DEFAULT '[]',
  views JSONB NOT NULL DEFAULT '[]',
  created_at BIGINT NOT NULL DEFAULT EXTRACT(EPOCH FROM NOW()) * 1000,
  updated_at BIGINT NOT NULL DEFAULT EXTRACT(EPOCH FROM NOW()) * 1000,
  FOREIGN KEY (page_id) REFERENCES workspace_pages(id) ON DELETE CASCADE
);

-- Trigger para atualizar updated_at automaticamente em workspace_pages
CREATE OR REPLACE FUNCTION update_workspace_pages_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = EXTRACT(EPOCH FROM NOW()) * 1000;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER workspace_pages_updated_at_trigger
BEFORE UPDATE ON workspace_pages
FOR EACH ROW
EXECUTE FUNCTION update_workspace_pages_updated_at();

-- Trigger para atualizar updated_at automaticamente em workspace_boards
CREATE OR REPLACE FUNCTION update_workspace_boards_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = EXTRACT(EPOCH FROM NOW()) * 1000;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER workspace_boards_updated_at_trigger
BEFORE UPDATE ON workspace_boards
FOR EACH ROW
EXECUTE FUNCTION update_workspace_boards_updated_at();

-- Trigger para atualizar updated_at automaticamente em workspace_databases
CREATE OR REPLACE FUNCTION update_workspace_databases_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = EXTRACT(EPOCH FROM NOW()) * 1000;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER workspace_databases_updated_at_trigger
BEFORE UPDATE ON workspace_databases
FOR EACH ROW
EXECUTE FUNCTION update_workspace_databases_updated_at();

-- Índices para otimização de queries
CREATE INDEX IF NOT EXISTS idx_workspace_pages_tenant ON workspace_pages(tenant_id, client_id);
CREATE INDEX IF NOT EXISTS idx_workspace_pages_parent ON workspace_pages(parent_id);
CREATE INDEX IF NOT EXISTS idx_workspace_boards_tenant ON workspace_boards(tenant_id, client_id);
CREATE INDEX IF NOT EXISTS idx_workspace_databases_tenant ON workspace_databases(tenant_id, client_id);
CREATE INDEX IF NOT EXISTS idx_workspace_databases_page ON workspace_databases(page_id);

-- Comentários explicativos
COMMENT ON TABLE workspace_pages IS 'Armazena páginas do estilo Notion com blocos e hierarquia';
COMMENT ON TABLE workspace_boards IS 'Armazena quadros Kanban com listas, cards, labels e membros';
COMMENT ON TABLE workspace_databases IS 'Armazena databases do estilo Notion com colunas, linhas e visualizações';
