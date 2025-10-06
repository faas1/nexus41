# 📚 Índice de Documentação - ExecutiveAI Pro

## ⚠️ LEIA PRIMEIRO - IMPORTANTE!

**O CÓDIGO JÁ ESTÁ 100% CONECTADO!**

- ✅ workspace_pages → Salvando no Supabase
- ✅ workspace_boards → Salvando no Supabase (código pronto!)
- ✅ workspace_databases → Salvando no Supabase (código pronto!)

**Se não funcionar**: As tabelas não foram criadas no Supabase ou o schema não foi recarregado.

**Solução**: Execute `create_workspace_tables.sql` + `NOTIFY pgrst, 'reload schema';`

Veja: **`ANALISE_CONEXAO_WORKSPACE.md`** para análise técnica completa.

---

## 🎯 Documentos por Função

### ⚡ Setup Rápido
- **`QUICK_START.md`** - Setup em 5 minutos (recomendado para início)
- **`check-supabase-setup.sh`** - Script de verificação automática

### 📖 Guias Completos
- **`SUPABASE_WORKSPACE_SETUP_GUIDE.md`** - 🌟 **GUIA DEFINITIVO** (Use este!)
  - Setup completo passo a passo
  - Troubleshooting detalhado
  - Comandos SQL úteis
  - Checklist de configuração

### 📋 Referências Técnicas
- **`WORKSPACE_SETUP.md`** - Documentação técnica do workspace
- **`WORKSPACE_RLS_DOCUMENTATION.md`** - Detalhes sobre segurança RLS
- **`create_workspace_tables.sql`** - Script SQL para criar tabelas
- **`replit.md`** - Configurações e preferências do projeto

### 🏗️ Arquitetura
- **`ARCHITECTURE_NOTES.md`** - Notas de arquitetura do sistema

---

## 🚀 Fluxo Recomendado

### Para IMPORTAR projeto no Replit pela primeira vez:

1. **Leia**: `QUICK_START.md` (5 minutos)
2. **Configure secrets** no Replit
3. **Execute**: `bash check-supabase-setup.sh` (diagnóstico)
4. **Execute SQL**: `create_workspace_tables.sql` no Supabase
5. **Teste** a aplicação

### Para ENTENDER como funciona:

1. **Leia**: `SUPABASE_WORKSPACE_SETUP_GUIDE.md` (guia completo)
2. **Consulte**: `WORKSPACE_RLS_DOCUMENTATION.md` (segurança)

### Se tiver PROBLEMAS:

1. **Execute**: `bash check-supabase-setup.sh`
2. **Consulte**: Seção "Troubleshooting" do `SUPABASE_WORKSPACE_SETUP_GUIDE.md`
3. **Verifique**: Console do navegador (F12)

---

## 📁 Arquivos por Categoria

### Configuração
```
create_workspace_tables.sql  - SQL para criar tabelas
check-supabase-setup.sh     - Script de diagnóstico
replit.md                   - Configurações do projeto
```

### Documentação
```
QUICK_START.md                         - Início rápido
SUPABASE_WORKSPACE_SETUP_GUIDE.md     - Guia definitivo ⭐
WORKSPACE_SETUP.md                    - Docs técnicas
WORKSPACE_RLS_DOCUMENTATION.md        - Segurança RLS
ARCHITECTURE_NOTES.md                 - Arquitetura
```

### Código Fonte Principal
```
src/lib/workspaceStorage.ts           - Storage adapter
src/stores/notionStore.ts             - Estado do workspace
server/routes/workspace.ts            - API routes
src/lib/supabase.ts                   - Cliente Supabase
```

---

## 🎓 Para Desenvolvedores

### Entender o código:
1. **Frontend Storage**: `src/lib/workspaceStorage.ts`
2. **Estado Global**: `src/stores/notionStore.ts`
3. **Backend API**: `server/routes/workspace.ts`
4. **Cliente Supabase**: `src/lib/supabase.ts`

### Modificar tabelas:
1. Edite: `create_workspace_tables.sql`
2. Execute no Supabase SQL Editor
3. Execute: `NOTIFY pgrst, 'reload schema';`

### Debug:
1. Console navegador: Ver logs de save/load
2. Supabase Table Editor: Ver dados salvos
3. Script: `bash check-supabase-setup.sh`

---

## ⚙️ Secrets Necessárias

### Obrigatórias:
- `JWT_SECRET` - Autenticação
- `REACT_APP_SUPABASE_URL` - URL do Supabase
- `REACT_APP_SUPABASE_ANON_KEY` - Chave pública

### Opcionais:
- `DATABASE_URL` - Acesso direto PostgreSQL
- `DATABASE_DIRECT_URL` - URL de conexão direta
- `GOOGLE_CLIENT_ID` - Google Calendar
- `GOOGLE_CLIENT_SECRET` - Google Calendar
- `GOOGLE_REFRESH_TOKEN` - Google Calendar

---

## 🔍 Comandos Úteis

### Verificar setup:
```bash
bash check-supabase-setup.sh
```

### Ver logs:
```bash
# Logs do servidor
# Aba "Console" no Replit

# Logs do browser
# F12 > Console no navegador
```

### Limpar dados:
```sql
-- No Supabase SQL Editor:
TRUNCATE workspace_pages CASCADE;
TRUNCATE workspace_boards CASCADE;
TRUNCATE workspace_databases CASCADE;
```

### Recarregar schema:
```sql
-- No Supabase SQL Editor:
NOTIFY pgrst, 'reload schema';
```

---

## 📞 Suporte

### Problemas comuns:
- Ver seção "Troubleshooting" em `SUPABASE_WORKSPACE_SETUP_GUIDE.md`

### Documentação oficial:
- Supabase: https://supabase.com/docs
- React: https://react.dev
- Zustand: https://github.com/pmndrs/zustand

---

**Última atualização**: 06/10/2025
**Projeto**: ExecutiveAI Pro
**Versão**: 1.0
