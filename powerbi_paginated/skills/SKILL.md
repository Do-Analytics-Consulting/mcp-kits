---
name: mapa-de-skills
description: Central de mapeamento e roteamento de habilidades especialistas (skills) para o agente. Use sempre no início de uma conversa ou nova tarefa para identificar qual arquivo de skill ler e carregar de acordo com a necessidade do usuário.
---

# Central de Skills (Mapa de Roteamento)

Este repositório contém um conjunto de habilidades especialistas (**skills**) modulares. Ao receber qualquer solicitação do usuário, analise a lista abaixo para determinar qual skill atende melhor à necessidade e siga suas respectivas instruções.

---

## 🗺️ Mapa de Roteamento

### 1. Criador de Skills (`criador-de-skills`)
* **Descrição**: Auxilia o usuário no processo de criação de novas habilidades especialistas, conduzindo entrevistas interativas e garantindo nomes autoexplicativos.
* **Quando Usar**: Quando o usuário quiser criar uma nova skill, modificar diretrizes ou atualizar alguma habilidade do repositório.
* **Instruções da Skill**: Leia e siga as diretrizes em [CRIAR_SKILLS.md](./CRIAR_SKILLS.md)

---

## ⚙️ Diretrizes para o Agente

1. **Identificação**: No primeiro turno da interação com o usuário, localize qual domínio ele deseja trabalhar.
2. **Redirecionamento**: Abra o arquivo Markdown da skill identificada para carregar todo o contexto e instruções específicas de como proceder.
3. **Novas Skills**: Sempre que uma nova skill for criada no repositório, **este mapa (`SKILL.md`) deve ser atualizado** para incluí-la como uma nova opção no mapa de roteamento.
