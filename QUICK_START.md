# ⚡ Quick Start - Workspace + Supabase

## ⚠️ IMPORTANTE

**O código JÁ ESTÁ 100% CONECTADO!** Todas as 3 tabelas (pages, boards, databases) salvam automaticamente no Supabase.

**Se não está funcionando**: As tabelas não foram criadas. Veja passo 2 abaixo.

---

## 🚀 Setup em 5 Minutos

### 1️⃣ Adicionar Secrets (2 minutos)

No Replit, vá em **Tools > Secrets** e adicione:

```
JWT_SECRET = qualquer-texto-longo-123-xyz
REACT_APP_SUPABASE_URL = https://seu-projeto.supabase.co
REACT_APP_SUPABASE_ANON_KEY = eyJhbGciOiJIUzI1NiIsInR5c...
```

### 2️⃣ Criar Tabelas no Supabase (1 minuto)

No **Supabase SQL Editor**, execute:

```sql
-- Cole todo o conteúdo do arquivo: create_workspace_tables.sql
-- Depois execute:
NOTIFY pgrst, 'reload schema';
```

### 3️⃣ Instalar e Rodar (2 minutos)

```bash
npm install
# Aguarde terminar, depois:
# Clique no botão "Run"
```

### 4️⃣ Testar (30 segundos)

1. Faça login: **admin@empresa.com** / **123456**
2. Clique em **Workspace**
3. Crie uma página
4. Abra F12 > Console e veja:
   ```
   ✅ Workspace salvo no Supabase
   ```

## ✅ Pronto!

Seus dados agora são salvos permanentemente no Supabase! 🎉

**Problemas?** Veja: `SUPABASE_WORKSPACE_SETUP_GUIDE.md`

---

## 🔍 Verificação Rápida

Execute no terminal:

```bash
bash check-supabase-setup.sh
```

Isso mostra um relatório completo da configuração!
