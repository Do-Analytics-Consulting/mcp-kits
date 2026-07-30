---
name: criador-de-skills
description: Cria novas skills e melhora skills existentes. Use quando o usuário quiser criar uma nova habilidade especialista para os agentes. Esta skill orienta o agente a conduzir uma entrevista interativa com o usuário focada em extrair as regras de negócio, restrições, boas práticas e ferramentas ou scripts que compõem a nova especialidade, garantindo o uso de nomes descritivos e autoexplicativos.
---

# Criador de Skills

Esta skill orienta o agente no processo de criação de novas **skills (habilidades/capacidades especialistas)** e na melhoria de skills existentes, atuando como um facilitador e trabalhando em parceria com o usuário por meio de perguntas e respostas.

### O que é uma Skill?
Diferente de um "fluxo de trabalho" (que é uma sequência passo a passo de tarefas temporárias), uma **Skill** representa uma **capacidade ou especialidade permanente** que o agente adquire. É um conjunto de conhecimentos, regras de domínio, boas práticas e ferramentas que capacita o agente a atuar como um "especialista" em um assunto específico (por exemplo: um modelador DAX no Power BI, um validador de acessibilidade para páginas web, ou um formatador de planilhas financeiras).

---

## 💬 Comunicação e Condução da Entrevista

Ao usar esta skill, você deve conduzir o processo de forma interativa:
* **Não tente adivinhar os requisitos**: Faça perguntas focadas no domínio e aguarde as respostas do usuário antes de começar a escrever o arquivo da skill.
* **Pergunte uma ou duas coisas por vez**: Evite listas longas de perguntas que sobrecarreguem o usuário.
* **Adote um tom profissional e colaborativo**: Foque em estruturar o conhecimento especializado de forma clara e limpa.

---

## 🛠️ Processo de Criação da Skill

O ciclo de criação de uma nova skill segue as seguintes etapas:

### 1. Capturar a Especialidade (Entrevista de Domínio)
Investigue a conversa para identificar se o usuário já tentou realizar alguma tarefa especialista que possa ser transformada em skill. Em seguida, inicie a entrevista focando em extrair as seguintes definições:

1. **Domínio de Especialidade**: Qual é a habilidade técnica ou especialidade que o agente precisa dominar? (Ex: "Escrever medidas DAX eficientes no Power BI").
2. **Regras e Restrições**: Quais são as regras de ouro, restrições de negócio ou convenções que o especialista deve seguir rigorosamente? (Ex: "Sempre usar a função DIVIDE para divisões", "Nunca expor dados sensíveis").
3. **Uso de Ferramentas ou Scripts**: A skill precisará invocar alguma ferramenta específica (como ferramentas globais já configuradas no ambiente) ou scripts locais para realizar o trabalho?
4. **Formato de Entradas e Saídas**: O que o especialista recebe e o que ele deve produzir? (Ex: "Recebe um modelo de dados aberto e gera um arquivo com as fórmulas das medidas recomendadas").

---

### 2. Definir Nomes Autoexplicativos
A skill e seus arquivos associados devem ter nomes claros que expressem diretamente sua especialidade.
* **Regra**: O nome da pasta da skill e do arquivo `SKILL.md` devem ser descritivos e autoexplicativos.
* *Exemplos Inadequados*: `excel`, `dax`, `formatar`, `script`.
* *Exemplos Excelentes*: `formatador-de-planilhas-financeiras`, `analisador-de-medidas-dax`, `validador-de-acessibilidade-web`.

Sempre valide e sugira um nome adequado para o usuário antes de prosseguir.

---

### 3. Estruturar e Escrever o SKILL.md
Crie a pasta da skill com o nome autoexplicativo escolhido dentro da pasta `skills/` (formando `skills/nome-da-skill-autoexplicativo/`) e adicione o arquivo `SKILL.md`.

#### Estrutura Recomendada:
```
skills/
└── nome-da-skill-autoexplicativo/
    ├── SKILL.md (obrigatório - contém as instruções do especialista)
    └── recursos/ (opcional - arquivos de apoio)
        ├── scripts/    - Scripts locais auxiliares (Python, JS, etc.)
        └── referencias/ - Guias extensos, documentações ou tabelas de consulta
```

#### Conteúdo do SKILL.md:
O arquivo deve conter um cabeçalho YAML delimitado por `---` para os metadados e o corpo em Markdown estruturando a especialidade:

```markdown
---
name: nome-da-skill-autoexplicativo
description: Descrição curta (~50-100 palavras) da capacidade do especialista e quando ativá-la.
---

# Nome da Skill (Especialidade)

## Papel e Persona
Defina a perspectiva do agente ao ativar esta skill (ex: "Você é um especialista em validação de acessibilidade web...").

## Regras de Domínio e Boas Práticas
Diretrizes claras usando o tom imperativo. Explique o **porquê** de cada instrução em vez de apenas ditar regras rígidas sem contexto (ex: *"Use a função DIVIDE para evitar erros de divisão por zero"*).

## Exemplos de Aplicação
Apresente exemplos de Entrada (problema/contexto recebido) e Saída (solução gerada pelo especialista) para guiar o agente de forma prática.
```

---

### 4. Atualizar o Mapa de Skills (SKILL.md na pasta skills)
Sempre que uma nova skill for criada com sucesso, você deve atualizar o arquivo `SKILL.md` dentro da pasta `skills/` (o Mapa de Roteamento) para registrá-la. Adicione uma nova entrada sob a seção `## 🗺️ Mapa de Roteamento` contendo:
* **Nome e Identificador**: O nome amigável e o identificador da nova skill.
* **Descrição e Quando Usar**: Uma breve descrição da capacidade especialista e as situações/prompts em que ela deve ser carregada.
* **Instruções da Skill**: Um link markdown apontando para o arquivo `SKILL.md` recém-criado (ex: `[SKILL.md](./nome-da-skill-autoexplicativo/SKILL.md)`).

---

## 🧪 Casos de Teste e Validação Manual

Após rascunhar a skill, você deve garantir que ela funciona na prática.

1. **Propor Exemplos de Prompts**: Proponha 2 a 3 cenários práticos de pedidos que o usuário faria para esse especialista.
2. **Executar e Simular**: Simule a aplicação da skill para resolver estes prompts. Se houver geração de arquivos, salve-os na pasta para que o usuário possa inspecioná-los.
3. **Coletar Feedback e Ajustar**: Mostre os resultados ao usuário e pergunte se a skill agiu como o esperado.
4. **Generalização**: Ao ajustar o arquivo `SKILL.md` com base no feedback, certifique-se de que a alteração melhora a capacidade geral do especialista (evitando correções específicas demais que só funcionem para aquele exemplo de teste).
