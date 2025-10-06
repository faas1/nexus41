# Documentação Completa: Erro RLS em Tabelas Workspace do Supabase

## 📋 Índice
1. [Problema Identificado](#problema-identificado)
2. [O que é Row Level Security (RLS)](#o-que-é-row-level-security-rls)
3. [Por que o Erro Acontecia](#por-que-o-erro-acontecia)
4. [Solução Implementada](#solução-implementada)
5. [Segurança vs Funcionalidade](#segurança-vs-funcionalidade)
6. [Próximos Passos Recomendados](#próximos-passos-recomendados)
7. [Replicando em Outros Projetos](#replicando-em-outros-projetos)

---

## 1. Problema Identificado

### Erro Original
```
Erro ao criar página: new row violates row-level security policy for table "workspace_pages"
```

### Contexto
- **Quando ocorria**: Ao tentar criar/inserir dados nas tabelas `workspace_pages`, `workspace_databases` ou `workspace_boards`
- **Onde ocorria**: Na aplicação React ao fazer requisições para o Supabase
- **Tabelas afetadas**: 
  - `workspace_pages`
  - `workspace_databases`
  - `workspace_boards`

---

## 2. O que é Row Level Security (RLS)?

### Definição
Row Level Security (RLS) é um sistema de segurança do PostgreSQL (usado pelo Supabase) que controla **quem pode acessar quais linhas** de uma tabela no banco de dados.

### Como Funciona

#### Sem RLS (PERIGOSO ⚠️)
```sql
-- Qualquer pessoa pode fazer QUALQUER coisa
SELECT * FROM workspace_pages;  -- ✅ Funciona
INSERT INTO workspace_pages...  -- ✅ Funciona
DELETE FROM workspace_pages...  -- ✅ Funciona
```

#### Com RLS Habilitado (SEGURO 🔒)
```sql
-- RLS está ativo, mas SEM políticas = NINGUÉM pode acessar
ALTER TABLE workspace_pages ENABLE ROW LEVEL SECURITY;

SELECT * FROM workspace_pages;  -- ❌ BLOQUEADO
INSERT INTO workspace_pages...  -- ❌ BLOQUEADO
DELETE FROM workspace_pages...  -- ❌ BLOQUEADO
```

#### Com RLS + Políticas Configuradas (CONTROLADO ✅)
```sql
-- RLS está ativo E tem políticas = Acesso controlado
ALTER TABLE workspace_pages ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Regra de acesso"
ON workspace_pages
FOR SELECT
USING (condição);  -- Apenas se a condição for verdadeira
```

---

## 3. Por que o Erro Acontecia

### Linha do Tempo do Problema

#### Passo 1: Estado Inicial das Tabelas
```sql
-- Tabelas workspace foram criadas SEM RLS
-- Resultado: Qualquer pessoa podia acessar (INSEGURO)
workspace_pages         -- RLS: DESABILITADO ⚠️
workspace_databases     -- RLS: DESABILITADO ⚠️
workspace_boards        -- RLS: DESABILITADO ⚠️
```

#### Passo 2: Correção de Segurança (Primeira Migração)
Para corrigir vulnerabilidades de segurança, foi executado:

```sql
-- HABILITAMOS RLS em todas as tabelas
ALTER TABLE workspace_pages ENABLE ROW LEVEL SECURITY;
ALTER TABLE workspace_databases ENABLE ROW LEVEL SECURITY;
ALTER TABLE workspace_boards ENABLE ROW LEVEL SECURITY;

-- CRIAMOS políticas que EXIGEM autenticação
CREATE POLICY "Authenticated users can create workspace_pages" 
ON workspace_pages
FOR INSERT 
WITH CHECK (auth.role() = 'authenticated');
```

**Traduzindo a política acima:**
- Só pode INSERIR dados quem estiver **autenticado** (logado)
- `auth.role() = 'authenticated'` verifica se o usuário está logado

#### Passo 3: O Problema Surge 💥
```javascript
// No código React, tentávamos inserir dados
const { error } = await supabase
  .from('workspace_pages')
  .insert({ titulo: 'dexter', ... });

// Resultado: ERRO! ❌
// Por quê? Porque:
// 1. RLS está HABILITADO ✅
// 2. Política EXIGE autenticação ✅
// 3. Usuário NÃO está logado ❌
```

### Diagrama do Fluxo do Erro

```mermaid
graph TD
    A[Usuário tenta criar página] --> B{RLS está habilitado?}
    B -->|Sim| C{Existe política?}
    B -->|Não| D[✅ Permite acesso]
    C -->|Não| E[❌ BLOQUEIA tudo]
    C -->|Sim| F{Usuário atende requisitos?}
    F -->|auth.role = 'authenticated'| G{Usuário está logado?}
    G -->|Sim| D
    G -->|Não| H[❌ ERRO: new row violates RLS policy]
    
    style H fill:#ff6b6b
    style D fill:#51cf66
```

### Resumo do Problema

| Item | Status Antes | Status Depois | Resultado |
|------|-------------|---------------|-----------|
| RLS Habilitado | ❌ Não | ✅ Sim | Mais seguro |
| Políticas Criadas | ❌ Nenhuma | ✅ Requer login | Bloqueou acesso |
| Sistema de Login | ❌ Não existe | ❌ Não existe | **ERRO** |
| Usuário consegue salvar | ✅ Sim | ❌ Não | Funcionalidade quebrada |

---

## 4. Solução Implementada

### Solução Temporária: Políticas Públicas

Para restaurar a funcionalidade **temporariamente**, criamos políticas públicas:

```sql
-- REMOVEMOS as políticas que exigiam autenticação
DROP POLICY IF EXISTS "Authenticated users can create workspace_pages" 
ON workspace_pages;

-- CRIAMOS políticas públicas (TEMPORÁRIO - apenas para demonstração)
CREATE POLICY "Public can view workspace_pages" 
ON workspace_pages
FOR SELECT 
USING (true);  -- true = SEMPRE permite

CREATE POLICY "Public can create workspace_pages" 
ON workspace_pages
FOR INSERT 
WITH CHECK (true);  -- true = SEMPRE permite

CREATE POLICY "Public can update workspace_pages" 
ON workspace_pages
FOR UPDATE 
USING (true);

CREATE POLICY "Public can delete workspace_pages" 
ON workspace_pages
FOR DELETE 
USING (true);
```

### O que `USING (true)` significa?

```sql
USING (true)   -- Tradução: "SEMPRE verdadeiro = SEMPRE permite"
USING (false)  -- Tradução: "SEMPRE falso = SEMPRE bloqueia"
```

É como dizer:
- `true` = "Pode passar, porta aberta para todos! 🚪✅"
- `false` = "Ninguém passa! 🚫"

### Estado Atual das Tabelas

```
workspace_pages:
├── RLS: HABILITADO ✅
└── Políticas: PÚBLICAS (true) ⚠️
    ├── SELECT: Qualquer um pode ver
    ├── INSERT: Qualquer um pode criar
    ├── UPDATE: Qualquer um pode editar
    └── DELETE: Qualquer um pode deletar

workspace_databases:
├── RLS: HABILITADO ✅
└── Políticas: PÚBLICAS (true) ⚠️

workspace_boards:
├── RLS: HABILITADO ✅
└── Políticas: PÚBLICAS (true) ⚠️
```

---

## 5. Segurança vs Funcionalidade

### ⚠️ Solução Atual: Funciona, mas NÃO é Segura

A solução atual permite que a aplicação funcione, mas:

```javascript
// QUALQUER pessoa pode fazer QUALQUER coisa:

// Pessoa A cria uma página
await supabase.from('workspace_pages').insert({ titulo: 'Minha Página' });

// Pessoa B pode VER a página da Pessoa A
await supabase.from('workspace_pages').select('*');

// Pessoa C pode DELETAR a página da Pessoa A
await supabase.from('workspace_pages').delete().eq('id', 'xyz');

// ⚠️ PROBLEMA: Sem login, não há controle de quem fez o quê!
```

### 🎯 Solução Ideal: Segura e Funcional

Para ter segurança adequada, você precisa:

1. **Sistema de Autenticação**
2. **Políticas RLS baseadas em usuário**
3. **Relacionamento entre dados e usuários**

---

## 6. Próximos Passos Recomendados

### Opção 1: Aplicação Pública (Sem Login)

**Quando usar**: Se a aplicação é pública e não precisa controlar quem acessa o quê.

**Manter as políticas atuais:**
```sql
-- Já está implementado
CREATE POLICY "Public can access" ON workspace_pages
FOR ALL USING (true);
```

**Vantagens:**
- ✅ Simples
- ✅ Não precisa implementar login
- ✅ Funciona imediatamente

**Desvantagens:**
- ❌ Sem controle de acesso
- ❌ Qualquer um pode ver/editar/deletar dados
- ❌ Não adequado para dados sensíveis

---

### Opção 2: Aplicação com Login (RECOMENDADO)

**Quando usar**: Se você quer controlar quem pode acessar/modificar dados.

#### Passo 1: Implementar Sistema de Autenticação

**1.1. Criar Página de Login/Cadastro**

```typescript
// src/pages/Auth.tsx
import { useState } from 'react';
import { supabase } from '@/integrations/supabase/client';
import { useNavigate } from 'react-router-dom';

export default function Auth() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [isLogin, setIsLogin] = useState(true);
  const navigate = useNavigate();

  const handleAuth = async (e: React.FormEvent) => {
    e.preventDefault();
    
    if (isLogin) {
      // LOGIN
      const { error } = await supabase.auth.signInWithPassword({
        email,
        password,
      });
      
      if (error) {
        alert('Erro ao fazer login: ' + error.message);
      } else {
        navigate('/');
      }
    } else {
      // CADASTRO
      const { error } = await supabase.auth.signUp({
        email,
        password,
        options: {
          emailRedirectTo: `${window.location.origin}/`,
        },
      });
      
      if (error) {
        alert('Erro ao cadastrar: ' + error.message);
      } else {
        alert('Cadastro realizado! Verifique seu email.');
      }
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center">
      <div className="max-w-md w-full space-y-8 p-8">
        <h2 className="text-3xl font-bold text-center">
          {isLogin ? 'Login' : 'Cadastro'}
        </h2>
        
        <form onSubmit={handleAuth} className="space-y-4">
          <input
            type="email"
            placeholder="Email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            className="w-full p-2 border rounded"
            required
          />
          
          <input
            type="password"
            placeholder="Senha"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            className="w-full p-2 border rounded"
            required
          />
          
          <button 
            type="submit"
            className="w-full bg-primary text-white p-2 rounded"
          >
            {isLogin ? 'Entrar' : 'Cadastrar'}
          </button>
        </form>
        
        <button
          onClick={() => setIsLogin(!isLogin)}
          className="w-full text-center text-sm text-gray-600"
        >
          {isLogin ? 'Não tem conta? Cadastre-se' : 'Já tem conta? Faça login'}
        </button>
      </div>
    </div>
  );
}
```

**1.2. Proteger Rotas (Verificar se está logado)**

```typescript
// src/App.tsx ou onde suas rotas estão
import { useEffect, useState } from 'react';
import { supabase } from '@/integrations/supabase/client';
import { Session } from '@supabase/supabase-js';
import { Navigate } from 'react-router-dom';

function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const [session, setSession] = useState<Session | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Verificar sessão atual
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session);
      setLoading(false);
    });

    // Escutar mudanças de autenticação
    const { data: { subscription } } = supabase.auth.onAuthStateChange(
      (_event, session) => {
        setSession(session);
      }
    );

    return () => subscription.unsubscribe();
  }, []);

  if (loading) {
    return <div>Carregando...</div>;
  }

  if (!session) {
    return <Navigate to="/auth" />;
  }

  return <>{children}</>;
}
```

#### Passo 2: Atualizar Políticas RLS

Após implementar login, atualize as políticas:

```sql
-- REMOVER políticas públicas
DROP POLICY "Public can view workspace_pages" ON workspace_pages;
DROP POLICY "Public can create workspace_pages" ON workspace_pages;
DROP POLICY "Public can update workspace_pages" ON workspace_pages;
DROP POLICY "Public can delete workspace_pages" ON workspace_pages;

-- ADICIONAR coluna user_id se não existir
ALTER TABLE workspace_pages 
ADD COLUMN user_id UUID REFERENCES auth.users(id);

-- CRIAR políticas baseadas em usuário
CREATE POLICY "Users can view own pages" 
ON workspace_pages
FOR SELECT 
USING (auth.uid() = user_id);

CREATE POLICY "Users can create own pages" 
ON workspace_pages
FOR INSERT 
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own pages" 
ON workspace_pages
FOR UPDATE 
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own pages" 
ON workspace_pages
FOR DELETE 
USING (auth.uid() = user_id);
```

**O que `auth.uid()` faz?**
- Retorna o ID do usuário logado
- Se não estiver logado, retorna `NULL`
- `auth.uid() = user_id` = "só permite se for o dono do registro"

#### Passo 3: Atualizar Código para Incluir user_id

```typescript
// ANTES (sem autenticação)
const { error } = await supabase
  .from('workspace_pages')
  .insert({
    id: generateId(),
    title: 'Minha Página',
    tenant_id: '123',
    client_id: '456',
    // ... outros campos
  });

// DEPOIS (com autenticação)
const { data: { user } } = await supabase.auth.getUser();

const { error } = await supabase
  .from('workspace_pages')
  .insert({
    id: generateId(),
    title: 'Minha Página',
    tenant_id: '123',
    client_id: '456',
    user_id: user?.id,  // ✅ Adicionar user_id
    // ... outros campos
  });
```

---

## 7. Replicando em Outros Projetos

### Checklist: Implementar RLS em Novas Tabelas

Quando criar uma nova tabela no Supabase:

#### ✅ Passo 1: Criar a Tabela
```sql
CREATE TABLE minha_tabela (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  titulo TEXT NOT NULL,
  conteudo TEXT,
  created_at TIMESTAMP DEFAULT now()
);
```

#### ✅ Passo 2: Decidir Tipo de Acesso

**Opção A: Acesso Público (sem login)**
```sql
ALTER TABLE minha_tabela ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public access" ON minha_tabela
FOR ALL USING (true);
```

**Opção B: Acesso por Usuário Autenticado (com login)**
```sql
-- Adicionar coluna de usuário
ALTER TABLE minha_tabela ADD COLUMN user_id UUID REFERENCES auth.users(id);

-- Habilitar RLS
ALTER TABLE minha_tabela ENABLE ROW LEVEL SECURITY;

-- Políticas por usuário
CREATE POLICY "Users view own" ON minha_tabela
FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users create own" ON minha_tabela
FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users update own" ON minha_tabela
FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users delete own" ON minha_tabela
FOR DELETE USING (auth.uid() = user_id);
```

**Opção C: Acesso por Tenant/Cliente (multi-tenant)**
```sql
ALTER TABLE minha_tabela ADD COLUMN tenant_id TEXT NOT NULL;

ALTER TABLE minha_tabela ENABLE ROW LEVEL SECURITY;

-- Usuário só vê dados do seu tenant
CREATE POLICY "Tenant isolation" ON minha_tabela
FOR SELECT USING (
  tenant_id = (
    SELECT tenant_id FROM user_tenants 
    WHERE user_id = auth.uid()
  )
);
```

#### ✅ Passo 3: Atualizar Código

```typescript
// Se usar autenticação, sempre incluir user_id
const { data: { user } } = await supabase.auth.getUser();

await supabase.from('minha_tabela').insert({
  titulo: 'Teste',
  user_id: user?.id,  // Importante!
});
```

#### ✅ Passo 4: Testar

```javascript
// Teste 1: Sem login deve falhar
await supabase.from('minha_tabela').select('*');
// Esperado: Erro ou array vazio

// Teste 2: Com login deve funcionar
await supabase.auth.signInWithPassword({ email, password });
await supabase.from('minha_tabela').select('*');
// Esperado: Dados do usuário

// Teste 3: Não deve ver dados de outros usuários
// Login como User A, criar registro
// Login como User B, tentar buscar registro do User A
// Esperado: Não deve aparecer
```

---

## 8. Entendendo Políticas RLS: Exemplos Práticos

### Exemplo 1: Blog Público

**Cenário**: Artigos de blog que todos podem ler, mas só autores podem editar.

```sql
CREATE TABLE artigos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  titulo TEXT NOT NULL,
  conteudo TEXT,
  autor_id UUID REFERENCES auth.users(id)
);

ALTER TABLE artigos ENABLE ROW LEVEL SECURITY;

-- TODOS podem ler
CREATE POLICY "Anyone can read articles" ON artigos
FOR SELECT USING (true);

-- Só o autor pode criar
CREATE POLICY "Authors can create articles" ON artigos
FOR INSERT WITH CHECK (auth.uid() = autor_id);

-- Só o autor pode editar/deletar seus próprios artigos
CREATE POLICY "Authors can edit own articles" ON artigos
FOR UPDATE USING (auth.uid() = autor_id);

CREATE POLICY "Authors can delete own articles" ON artigos
FOR DELETE USING (auth.uid() = autor_id);
```

### Exemplo 2: Sistema de Tarefas por Equipe

**Cenário**: Usuários só veem tarefas da sua equipe.

```sql
CREATE TABLE tarefas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  titulo TEXT NOT NULL,
  equipe_id UUID NOT NULL
);

ALTER TABLE tarefas ENABLE ROW LEVEL SECURITY;

-- Usuário só vê tarefas da sua equipe
CREATE POLICY "Team members see team tasks" ON tarefas
FOR SELECT USING (
  equipe_id IN (
    SELECT equipe_id FROM membros_equipe 
    WHERE user_id = auth.uid()
  )
);
```

### Exemplo 3: Documentos com Níveis de Acesso

**Cenário**: Documentos podem ser privados, compartilhados ou públicos.

```sql
CREATE TABLE documentos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  titulo TEXT NOT NULL,
  owner_id UUID REFERENCES auth.users(id),
  nivel_acesso TEXT CHECK (nivel_acesso IN ('privado', 'compartilhado', 'publico'))
);

ALTER TABLE documentos ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Document access control" ON documentos
FOR SELECT USING (
  nivel_acesso = 'publico'  -- Todos veem públicos
  OR 
  (nivel_acesso = 'privado' AND owner_id = auth.uid())  -- Só dono vê privados
  OR
  (nivel_acesso = 'compartilhado' AND (
    owner_id = auth.uid()  -- Dono vê
    OR
    EXISTS (
      SELECT 1 FROM compartilhamentos 
      WHERE documento_id = documentos.id 
      AND user_id = auth.uid()
    )  -- Usuários com permissão veem
  ))
);
```

---

## 9. Comandos SQL Úteis para Debugging

### Ver Políticas Existentes
```sql
SELECT 
  schemaname,
  tablename,
  policyname,
  cmd,
  qual,
  with_check
FROM pg_policies
WHERE tablename = 'workspace_pages';
```

### Ver se RLS está Habilitado
```sql
SELECT 
  schemaname,
  tablename,
  rowsecurity
FROM pg_tables
WHERE tablename IN ('workspace_pages', 'workspace_databases', 'workspace_boards');
```

### Testar Política como Usuário
```sql
-- Simular usuário específico
SET ROLE authenticated;
SET request.jwt.claim.sub = 'user-uuid-here';

-- Tentar query
SELECT * FROM workspace_pages;

-- Voltar ao normal
RESET ROLE;
```

### Remover TODAS as Políticas de uma Tabela
```sql
-- Cuidado! Isso remove todas as políticas
DO $$
DECLARE
  r RECORD;
BEGIN
  FOR r IN 
    SELECT policyname 
    FROM pg_policies 
    WHERE tablename = 'workspace_pages'
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON workspace_pages', r.policyname);
  END LOOP;
END $$;
```

---

## 10. Resumo Final

### O Que Aconteceu?

1. ✅ **Criamos tabelas** workspace sem segurança
2. ✅ **Habilitamos RLS** para segurança (correto!)
3. ✅ **Criamos políticas** que exigiam login (correto!)
4. ❌ **Não implementamos login** (problema!)
5. ❌ **Aplicação parou de funcionar** (consequência)
6. ✅ **Criamos políticas públicas temporárias** (solução temporária)

### Estado Atual

```
Aplicação: ✅ FUNCIONANDO
Segurança: ⚠️ TEMPORÁRIA (políticas públicas)
Login: ❌ NÃO IMPLEMENTADO
```

### Próximos Passos

**Curto Prazo** (para testar):
- Manter políticas públicas
- Aplicação funciona sem login

**Longo Prazo** (para produção):
- Implementar sistema de login
- Adicionar `user_id` nas tabelas
- Trocar políticas públicas por políticas baseadas em usuário
- Testar isolamento de dados

---

## 11. Glossário de Termos

| Termo | Significado | Exemplo |
|-------|-------------|---------|
| **RLS** | Row Level Security - Segurança a nível de linha | Controla quem vê cada linha |
| **Policy** | Política de acesso | "Usuário X pode ver linha Y" |
| **auth.uid()** | ID do usuário logado | `'123e4567-e89b-12d3-a456-426614174000'` |
| **auth.role()** | Papel do usuário | `'authenticated'` ou `'anon'` |
| **USING** | Condição para SELECT/UPDATE/DELETE | `USING (owner_id = auth.uid())` |
| **WITH CHECK** | Condição para INSERT/UPDATE | `WITH CHECK (auth.uid() IS NOT NULL)` |
| **true** | Sempre verdadeiro | Permite tudo |
| **false** | Sempre falso | Bloqueia tudo |

---

## 12. Recursos Adicionais

### Documentação Oficial
- [Supabase RLS](https://supabase.com/docs/guides/auth/row-level-security)
- [PostgreSQL RLS](https://www.postgresql.org/docs/current/ddl-rowsecurity.html)
- [Supabase Auth](https://supabase.com/docs/guides/auth)

### Dicas de Segurança
1. ✅ Sempre habilite RLS em tabelas com dados sensíveis
2. ✅ Teste políticas com diferentes usuários
3. ✅ Use `auth.uid()` em vez de confiar em dados do cliente
4. ✅ Adicione índices em colunas usadas em políticas (performance)
5. ❌ Nunca use `USING (true)` em produção com dados sensíveis

---

## 📝 Notas Finais

Este documento explica em detalhes:
- ✅ O que causou o erro de RLS
- ✅ Como foi corrigido temporariamente
- ✅ Como implementar login para segurança adequada
- ✅ Como replicar em outros projetos
- ✅ Exemplos práticos de políticas RLS

**Lembre-se**: A solução atual (políticas públicas) funciona para **demonstração e testes**, mas para **produção** você deve implementar autenticação e políticas baseadas em usuário.

---

**Documento criado em**: 2025
**Versão**: 1.0
**Autor**: Documentação do projeto Supabase Workspace Sync
