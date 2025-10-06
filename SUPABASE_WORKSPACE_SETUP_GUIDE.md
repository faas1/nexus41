# 🚀 Guia Definitivo: Configuração Workspace + Supabase

## ⚠️ IMPORTANTE - LEIA PRIMEIRO!

**O código JÁ ESTÁ 100% CONECTADO!** ✅

- ✅ workspace_pages → conectado e salvando no Supabase
- ✅ workspace_boards → conectado e salvando no Supabase  
- ✅ workspace_databases → conectado e salvando no Supabase

**SE NÃO ESTÁ FUNCIONANDO**: As tabelas não foram criadas no Supabase!

Execute o SQL do arquivo `create_workspace_tables.sql` + `NOTIFY pgrst, 'reload schema';`

---

## 📋 Índice Rápido
1. [Secrets Necessárias](#1-secrets-necessárias)
2. [Setup Completo Passo a Passo](#2-setup-completo-passo-a-passo)
3. [Verificação e Testes](#3-verificação-e-testes)
4. [Troubleshooting](#4-troubleshooting)

---

## 1. Secrets Necessárias

### ✅ Obrigatórias (App não funciona sem estas):

```bash
JWT_SECRET
# O que é: Chave secreta para autenticação JWT
# Onde usar: Qualquer texto longo e aleatório
# Exemplo: minha-super-senha-secreta-123-xyz-abc
```

### ⚠️ Essenciais para Workspace (recomendadas):

```bash
REACT_APP_SUPABASE_URL
# O que é: URL do seu projeto Supabase
# Onde encontrar: Supabase Dashboard > Settings > API > Project URL
# Exemplo: https://xyzcompany.supabase.co

REACT_APP_SUPABASE_ANON_KEY
# O que é: Chave pública (anon/public) do Supabase
# Onde encontrar: Supabase Dashboard > Settings > API > Project API keys > anon public
# Exemplo: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### 🔧 Opcionais (para recursos avançados):

```bash
DATABASE_URL
# Para acesso direto ao PostgreSQL (opcional)
# Formato: postgresql://usuario:senha@host:5432/database

DATABASE_DIRECT_URL
# URL de conexão direta (opcional)

GOOGLE_CLIENT_ID
GOOGLE_CLIENT_SECRET
GOOGLE_REFRESH_TOKEN
# Para integração com Google Calendar (opcional)
```

---

## 2. Setup Completo Passo a Passo

### 📦 PASSO 1: Importar Projeto no Replit

1. Faça upload do arquivo ZIP para o Replit
2. Aguarde a extração dos arquivos
3. **NÃO execute nada ainda**

### 🔐 PASSO 2: Configurar Secrets

1. No Replit, clique em **"Tools"** (barra lateral) > **"Secrets"**
2. Adicione as secrets obrigatórias:

```
Key: JWT_SECRET
Value: [qualquer texto longo]

Key: REACT_APP_SUPABASE_URL
Value: https://seu-projeto.supabase.co

Key: REACT_APP_SUPABASE_ANON_KEY
Value: [sua chave anon do Supabase]
```

3. Clique em **"Add new secret"** para cada uma

### 🗄️ PASSO 3: Criar Tabelas no Supabase

**IMPORTANTE**: Este passo é obrigatório na primeira vez!

1. Acesse [Supabase Dashboard](https://supabase.com/dashboard)
2. Selecione seu projeto
3. No menu lateral, clique em **"SQL Editor"**
4. Clique em **"New query"**
5. Copie o conteúdo COMPLETO do arquivo: `create_workspace_tables.sql`
6. Cole no editor SQL
7. Clique em **"Run"** (Ctrl/Cmd + Enter)
8. ✅ Verifique: deve aparecer "Success. No rows returned"

### 🔄 PASSO 4: Recarregar Schema do Supabase

**CRÍTICO**: Sem este passo, as tabelas não funcionam!

No mesmo **SQL Editor** do Supabase, execute:

```sql
NOTIFY pgrst, 'reload schema';
```

✅ Isso força o Supabase a reconhecer as novas tabelas imediatamente.

### ⚙️ PASSO 5: Instalar Dependências (se necessário)

No Replit, abra o **Shell** e execute:

```bash
npm install
```

Aguarde a instalação completar (~30-60 segundos).

### ▶️ PASSO 6: Iniciar Aplicação

1. Clique no botão **"Run"** no Replit
2. Aguarde ~30 segundos para o servidor iniciar
3. Abra o **Webview** para ver a aplicação

---

## 3. Verificação e Testes

### ✅ Teste 1: Verificar Console do Navegador

1. Abra a aplicação no Replit Webview
2. Pressione **F12** para abrir Developer Tools
3. Vá na aba **Console**
4. Procure por estas mensagens:

```
✅ SUCESSO - Você deve ver:
✅ Workspace carregado do Supabase: {pages: X, boards: Y, databases: Z}
✅ Workspace salvo diretamente no Supabase: {pages: 1, boards: 0, databases: 0}

❌ ERRO - Se aparecer:
❌ Erro ao carregar do Supabase
❌ Sem token de autenticação
❌ Could not find table 'workspace_pages' in schema cache
```

### ✅ Teste 2: Criar uma Página no Workspace

1. Na aplicação, clique em **"Workspace"** no menu
2. Clique em **"+ Nova Página"**
3. Digite um título (ex: "Teste")
4. Adicione algum conteúdo
5. Aguarde 1-2 segundos (auto-save)

### ✅ Teste 3: Verificar no Supabase

1. Vá ao **Supabase Dashboard**
2. Clique em **"Table Editor"** (menu lateral)
3. Selecione a tabela **"workspace_pages"**
4. **Você deve ver** sua página criada com:
   - `title`: "Teste"
   - `blocks`: JSON com o conteúdo
   - `tenant_id`: "tenant_a"
   - `client_id`: "1"

### ✅ Teste 4: Verificar Persistência

1. **Feche** a aba do navegador
2. **Abra** novamente a aplicação
3. Vá em **"Workspace"**
4. **Sua página deve estar lá!** ✅

Se a página permaneceu, significa que está salvando corretamente no Supabase! 🎉

---

## 4. Troubleshooting

### ❌ Erro: "Could not find table workspace_pages in schema cache"

**Causa**: O Supabase não reconheceu as tabelas ainda.

**Solução**:
```sql
-- Execute no SQL Editor do Supabase:
NOTIFY pgrst, 'reload schema';
```

Depois, recarregue a página do Replit.

---

### ❌ Erro: "Sem token de autenticação - usando localStorage fallback"

**Causa**: Você não está logado na aplicação.

**Solução**:
1. Faça login com: **admin@empresa.com** / senha: **123456**
2. Após o login, o workspace começará a salvar no Supabase

---

### ❌ Erro: "new row violates row-level security policy"

**Causa**: Políticas RLS muito restritivas.

**Solução**: Execute no SQL Editor do Supabase:

```sql
-- Remover políticas restritivas antigas
DROP POLICY IF EXISTS "Authenticated users can create workspace_pages" ON workspace_pages;
DROP POLICY IF EXISTS "Authenticated users can view workspace_pages" ON workspace_pages;

-- Criar políticas públicas (para demonstração)
CREATE POLICY "Public can view workspace_pages" 
ON workspace_pages FOR SELECT USING (true);

CREATE POLICY "Public can create workspace_pages" 
ON workspace_pages FOR INSERT WITH CHECK (true);

CREATE POLICY "Public can update workspace_pages" 
ON workspace_pages FOR UPDATE USING (true);

CREATE POLICY "Public can delete workspace_pages" 
ON workspace_pages FOR DELETE USING (true);

-- Repetir para workspace_boards
DROP POLICY IF EXISTS "Authenticated users can create workspace_boards" ON workspace_boards;
CREATE POLICY "Public can view workspace_boards" ON workspace_boards FOR SELECT USING (true);
CREATE POLICY "Public can create workspace_boards" ON workspace_boards FOR INSERT WITH CHECK (true);
CREATE POLICY "Public can update workspace_boards" ON workspace_boards FOR UPDATE USING (true);
CREATE POLICY "Public can delete workspace_boards" ON workspace_boards FOR DELETE USING (true);

-- Repetir para workspace_databases
DROP POLICY IF EXISTS "Authenticated users can create workspace_databases" ON workspace_databases;
CREATE POLICY "Public can view workspace_databases" ON workspace_databases FOR SELECT USING (true);
CREATE POLICY "Public can create workspace_databases" ON workspace_databases FOR INSERT WITH CHECK (true);
CREATE POLICY "Public can update workspace_databases" ON workspace_databases FOR UPDATE USING (true);
CREATE POLICY "Public can delete workspace_databases" ON workspace_databases FOR DELETE USING (true);

-- Recarregar schema
NOTIFY pgrst, 'reload schema';
```

---

### ❌ Dados salvam no localStorage mas não no Supabase

**Verifique**:
1. ✅ Secrets configuradas corretamente?
2. ✅ Tabelas criadas no Supabase?
3. ✅ Schema recarregado (`NOTIFY pgrst`)?
4. ✅ Está logado na aplicação?
5. ✅ Console mostra "✅ Workspace salvo no Supabase"?

**Solução**:
- Abra o console do navegador (F12)
- Procure por erros em vermelho
- Compartilhe o erro para diagnóstico

---

### ❌ Página em branco / não carrega

**Solução**:
```bash
# No Shell do Replit:
npm install
# Aguarde terminar

# Reinicie o workflow:
# Clique no botão "Stop" e depois "Run" novamente
```

---

## 5. Checklist Final de Configuração

Antes de usar o workspace, confirme:

- [ ] ✅ `JWT_SECRET` configurada no Replit Secrets
- [ ] ✅ `REACT_APP_SUPABASE_URL` configurada no Replit Secrets
- [ ] ✅ `REACT_APP_SUPABASE_ANON_KEY` configurada no Replit Secrets
- [ ] ✅ Arquivo `create_workspace_tables.sql` executado no Supabase
- [ ] ✅ Comando `NOTIFY pgrst, 'reload schema'` executado no Supabase
- [ ] ✅ Políticas RLS configuradas (públicas para demonstração)
- [ ] ✅ `npm install` executado (se necessário)
- [ ] ✅ Aplicação rodando (botão Run)
- [ ] ✅ Login feito (admin@empresa.com / 123456)
- [ ] ✅ Console mostra "✅ Workspace carregado do Supabase"
- [ ] ✅ Teste de criação de página funcionou
- [ ] ✅ Dados aparecem no Supabase Table Editor

---

## 6. Comandos Úteis

### Ver dados no Supabase via SQL:

```sql
-- Ver todas as páginas
SELECT id, title, icon, created_at 
FROM workspace_pages 
ORDER BY created_at DESC;

-- Ver conteúdo completo de uma página
SELECT * FROM workspace_pages WHERE title = 'Seu Título';

-- Contar registros
SELECT 
  'pages' as tipo, COUNT(*) as total FROM workspace_pages
UNION ALL
SELECT 'boards', COUNT(*) FROM workspace_boards
UNION ALL
SELECT 'databases', COUNT(*) FROM workspace_databases;

-- Limpar todos os dados (cuidado!)
TRUNCATE workspace_pages CASCADE;
TRUNCATE workspace_boards CASCADE;
TRUNCATE workspace_databases CASCADE;
```

---

## 7. Resumo de Funcionamento

### Como o sistema funciona:

```
1. Usuário edita no Workspace (frontend React)
   ↓
2. Zustand detecta mudança no estado
   ↓
3. workspaceStorage.ts salva com debounce (1 segundo)
   ↓
4. Supabase client envia dados (JSONB)
   ↓
5. PostgreSQL salva nas tabelas workspace_*
   ↓
6. Dados persistem permanentemente! ✅
```

### Fluxo de carregamento:

```
1. Aplicação inicia
   ↓
2. workspaceStorage.ts tenta carregar do Supabase
   ↓
3. Se encontrar dados → carrega do Supabase ✅
   ↓
4. Se não encontrar → usa localStorage (fallback)
   ↓
5. Estado carregado no Zustand
   ↓
6. Interface React renderiza
```

---

## 8. Arquitetura Técnica

### Frontend:
- **React 18** + TypeScript
- **Zustand** para gerenciamento de estado
- **@supabase/supabase-js** para cliente Supabase
- **Custom storage adapter** (`workspaceStorage.ts`)

### Backend:
- **Express.js** (API opcional, não usada para workspace)
- **Supabase** (banco de dados PostgreSQL)
- **PostgREST** (API automática do Supabase)

### Banco de Dados:
- **PostgreSQL 15+**
- **3 tabelas**: workspace_pages, workspace_boards, workspace_databases
- **Colunas JSONB** para dados estruturados
- **Row Level Security** (RLS) configurado

---

## 9. Segurança

### ⚠️ Configuração Atual (Demonstração):
- Políticas RLS **públicas** (`USING (true)`)
- Qualquer pessoa pode criar/editar/deletar
- **NÃO recomendado para produção**

### ✅ Configuração Recomendada (Produção):
- Implementar autenticação com Supabase Auth
- Políticas RLS baseadas em `auth.uid()`
- Isolamento por usuário/tenant
- Ver documento: `WORKSPACE_RLS_DOCUMENTATION.md`

---

## 10. Suporte

### Logs úteis:

**Frontend (Console do navegador):**
```javascript
// Ver estado atual do workspace
console.log(localStorage.getItem('notion-storage'))

// Forçar reload do Supabase
location.reload()
```

**Backend (Logs do servidor):**
- Abra a aba "Console" no Replit
- Procure por erros relacionados ao Supabase

### Contatos:
- Documentação do Supabase: https://supabase.com/docs
- Documentação do projeto: Ver `replit.md`

---

## ✅ Conclusão

Após seguir este guia:
- ✅ Workspace salva automaticamente no Supabase
- ✅ Dados persistem entre sessões
- ✅ Múltiplos usuários podem colaborar (se configurado)
- ✅ Backup automático no banco de dados
- ✅ Rápido e confiável

**Problemas?** Consulte a seção **Troubleshooting** acima!

---

**Última atualização**: 06/10/2025
**Versão do guia**: 1.0 (Definitiva)
