# ExecutiveAI Pro - Notas Arquiteturais

## Comparação: Replit vs Vercel

### Arquitetura Replit (Persistente)
- **Backend**: Express.js rodando continuamente na porta 3001
- **Estado**: Mantido em memória durante toda a execução
- **Credenciais**: Armazenadas criptografadas em arquivo + Map em memória
- **Workspace**: Cache em memória + persistência em arquivo/Supabase
- **Vantagem**: Estado compartilhado entre requests

### Arquitetura Vercel (Serverless)
- **Backend**: Serverless Functions isoladas (cada endpoint é uma função)
- **Estado**: Reiniciado a cada invocação (stateless)
- **Credenciais**: Devem vir de variáveis de ambiente ou KV store
- **Workspace**: Requer Supabase obrigatoriamente (sem cache em memória)
- **Vantagem**: Auto-scaling, CDN global, custos otimizados

## Mudanças Implementadas

### 1. Conversão de Rotas
**Replit (Express)**:
```typescript
app.post('/api/credentials', (req, res) => {
  // Acessa credentialsStorage (Map em memória)
  // Persiste em arquivo
});
```

**Vercel (Serverless)**:
```typescript
export default withAuth(async (req, res) => {
  // Deve usar variáveis de ambiente OU
  // Vercel KV / Supabase para persistência
});
```

### 2. Gerenciamento de Credenciais

#### Replit
- Arquivo `data/credentials.json` persiste dados
- `credentialsStorage` Map carregado na inicialização
- Criptografia AES-256-GCM em memória

#### Vercel
- ⚠️ Sem filesystem persistente
- Solução 1: **Variáveis de ambiente** (recomendado)
- Solução 2: Vercel KV (Redis)
- Solução 3: Tabela Supabase para credenciais

### 3. Workspace Persistence

#### Replit
- Cache em `workspaceStorage` Map
- Persistência via Supabase (opcional)
- Fallback para dados mockados

#### Vercel
- **Requer Supabase obrigatoriamente**
- Sem cache em memória (stateless)
- Cada request busca dados do Supabase

## Estrutura de Arquivos Vercel

```
api/
├── _utils/
│   ├── auth.ts           # Middleware de autenticação JWT
│   ├── credentials.ts    # Gerenciamento de credenciais
│   └── supabase.ts       # Cliente dinâmico Supabase
├── auth/
│   ├── login.ts          # POST /api/auth/login
│   └── validate.ts       # POST /api/auth/validate
├── credentials/
│   ├── index.ts          # GET /api/credentials
│   └── [integrationType].ts  # GET/PUT /api/credentials/:type
├── workspace/
│   ├── save.ts           # POST /api/workspace/save
│   └── load.ts           # GET /api/workspace/load
├── automation/
│   └── status.ts         # GET /api/automation/status
├── calendar-events.ts    # GET /api/calendar-events
└── dashboard-data.ts     # GET /api/dashboard-data
```

## ⚠️ Limitações Críticas no Vercel

### 1. Configuração de Credenciais via UI
**Replit**: ✅ Funciona (persiste em arquivo `data/credentials.json`)
**Vercel**: ❌ **NÃO FUNCIONA** (Map em memória perdida a cada cold start)

**Por quê?** `api/_utils/credentials.ts` usa Map em memória que é limpo a cada invocação serverless.

**Soluções**:
- **Opção 1 (Recomendada)**: Configure credenciais via variáveis de ambiente do Vercel
- **Opção 2**: Implemente Vercel KV (Redis)
- **Opção 3**: Crie tabela `tenant_credentials` no Supabase

### 2. Workspace sem Supabase
**Replit**: ✅ Funciona (usa dados mockados ou arquivo)
**Vercel**: ❌ **NÃO FUNCIONA** (retorna arrays vazios)

**Por quê?** Workspace depende de `getDynamicSupabaseClient` que só funciona com credenciais persistidas.

**Solução Obrigatória**: Configure Supabase via env vars + crie tabelas

### 3. Multi-tenant com Credenciais Diferentes
**Replit**: ✅ Funciona (cada tenant salva suas credenciais criptografadas)
**Vercel**: ❌ **NÃO FUNCIONA** (credenciais perdidas entre requests)

**Por quê?** Serverless stateless não mantém Map de credenciais por tenant.

**Solução**: Implemente Vercel KV ou tabela Supabase para credenciais

### 4. Cold Starts
**Replit**: Servidor sempre ativo
**Vercel**: ~500ms de cold start na primeira chamada

**Impacto**: Normal em serverless, não afeta funcionalidade

## Configuração Recomendada para Produção

### Variáveis de Ambiente Vercel

```env
# JWT
JWT_SECRET=seu-secret-super-seguro

# Supabase (obrigatório para workspace)
REACT_APP_SUPABASE_URL=https://xxx.supabase.co
REACT_APP_SUPABASE_ANON_KEY=eyJhbGc...

# Google Calendar (opcional)
GOOGLE_CLIENT_ID=xxx.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=GOC...
GOOGLE_REFRESH_TOKEN=1//...

# WhatsApp (opcional)
WHATSAPP_PHONE_NUMBER=+55...
WHATSAPP_API_KEY=...

# Criptografia (opcional, usa padrão dev se não definido)
CREDENTIALS_ENCRYPTION_KEY_BASE64=...
```

### Setup do Supabase

Execute os scripts SQL para criar as tabelas:

```sql
-- workspace_pages
CREATE TABLE workspace_pages (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  client_id TEXT NOT NULL,
  title TEXT,
  icon TEXT,
  cover_image TEXT,
  blocks JSONB,
  databases JSONB,
  created_at BIGINT,
  updated_at BIGINT
);

-- workspace_boards
CREATE TABLE workspace_boards (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  client_id TEXT NOT NULL,
  title TEXT,
  description TEXT,
  background_color TEXT,
  background_image TEXT,
  lists JSONB,
  cards JSONB,
  labels JSONB,
  members JSONB,
  settings JSONB,
  created_at BIGINT,
  updated_at BIGINT
);

-- workspace_databases
CREATE TABLE workspace_databases (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  client_id TEXT NOT NULL,
  title TEXT,
  icon TEXT,
  view_type TEXT,
  columns JSONB,
  rows JSONB,
  views JSONB,
  created_at BIGINT,
  updated_at BIGINT
);

-- Índices para performance
CREATE INDEX idx_pages_tenant ON workspace_pages(tenant_id, client_id);
CREATE INDEX idx_boards_tenant ON workspace_boards(tenant_id, client_id);
CREATE INDEX idx_databases_tenant ON workspace_databases(tenant_id, client_id);
```

## Próximos Passos (Opcional)

### Para Persistência Dinâmica de Credenciais

1. **Instalar Vercel KV**:
```bash
npm install @vercel/kv
```

2. **Modificar `api/_utils/credentials.ts`**:
```typescript
import { kv } from '@vercel/kv';

export async function saveCredentials(clientId: string, type: string, creds: any) {
  const encrypted = encrypt(JSON.stringify(creds));
  await kv.set(`creds:${clientId}:${type}`, encrypted);
}

export async function getCredentials(clientId: string, type: string) {
  const encrypted = await kv.get(`creds:${clientId}:${type}`);
  return encrypted ? JSON.parse(decrypt(encrypted)) : null;
}
```

3. **Criar Vercel KV no dashboard Vercel**

## Conclusão

A conversão para Vercel **adapta o dashboard para serverless** com as seguintes mudanças:

**✅ Funciona com env vars**:
- Dashboard e Analytics funcionais
- Google Calendar integrado
- Workspace via Supabase (obrigatório)
- Auto-scaling e CDN global

**❌ Não funciona (requer KV)**:
- Configuração dinâmica de credenciais via UI
- Multi-tenancy com credenciais diferentes por tenant
- Persistência de credenciais entre requests

**⚙️ Solução**:
- Use env vars para deploy simples (1 tenant)
- Implemente Vercel KV para paridade completa com Replit
- Ou crie tabela Supabase para credenciais dinâmicas
