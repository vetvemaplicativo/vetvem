# Cenários pendentes · Telas complementares

Estes estados ainda não foram exercitados no aparelho. Testar apenas no ambiente
de teste (emuladores + dados fictícios) ou com uma conta de teste descartável.
Nunca com dados reais.

| # | Cenário | Como provocar | O que conferir |
|---|---|---|---|
| 1 | Segunda confirmação de encerrar conta ("Tem certeza mesmo?") | Perfil → Encerrar conta → Continuar | Folha sem fechar ao tocar fora; botão vermelho com carregamento; Cancelar desabilitado durante o envio |
| 2 | Encerrar conta confirmado | Conta de teste descartável, tocar em Encerrar conta | Desconecta e volta ao login; dados apagados no emulador |
| 3 | Remover pet confirmado | Perfil → menu do pet → Remover pet → Remover | Pet some da lista; nenhum erro |
| 4 | Excluir cartão confirmado | Precisa de um cartão salvo no seed | Cartão some; limite de 5 volta a liberar "Adicionar cartão" |
| 5 | Excluir endereço | Endereços salvos → lixeira | Endereço some (exclusão é direta, sem confirmação, como antes) |
| 6 | Cancelar consulta com estorno (proposta e realocação) | Pedido de teste com proposta de horário ou realocação | Mensagem de sucesso; status vira cancelado; estorno chamado no stub |
| 7 | Confirmar horário alternativo | Pedido de teste com proposta | Status confirmado; folha fecha; aviso no topo |
| 8 | Escolher outro profissional (realocação) | Pedido de teste em realocação | Pedido passa para o novo profissional; diferença de valor tratada |
| 9 | Convite automático de avaliação na Início | Consulta concluída sem avaliação, mais de 20 h desde o último convite | Folha "Como foi o atendimento?"; "Agora não" conta como adiado; "Avaliar agora" abre a tela |
| 10 | Envio da avaliação | Tela Avaliar → nota + comentário → Enviar | Tela de agradecimento com as estrelas dadas |
| 11 | Histórico completo de consultas | Perfil → ver todas | Folha arrastável com cabeçalho novo e lista rolando |
| 12 | Prontuário com vacinas, medicamentos, anexos e complementos | Seed com prontuário completo | Seções com ícones novos; anexos abrem; PDF gera |
| 13 | Cancelar consulta pela lista (suporte) | Consultas → Cancelar | Folha com resumo; "Falar com o suporte" abre o e-mail preenchido |

Validado em 27/11/2026 (Android, 100% e 130%): abertura de todas as folhas,
textos, botões e o empilhamento de Validade e CVV no cartão.

## Testes de fluxo · 30/11/2026 (Android, emulador, dados fictícios)

Servidor de funções simulado devolvendo sucesso e aplicando o efeito no Firestore do emulador
(a lógica real das Cloud Functions não mudou no redesign). Verifica que cada botão chama a
função certa, com os dados certos, e que a tela reage.

| # | Resultado |
|---|---|
| 1 | OK: tocar fora não fecha; botão com carregamento; Cancelar desativado durante o envio |
| 2 | OK: deleteAccount chamado, conta apagada no emulador, volta ao login |
| 3 | OK: Cancelar mantém o pet; Remover tira da lista |
| 4 | OK: cartão excluído após confirmação |
| 5 | OK: endereço excluído direto |
| 6 | OK: respondToProposal choice=cancel e cancelRelocation chamados; aviso "Consulta cancelada" |
| 7 | OK: Voltar não confirma; Confirmar envia choice=0; aviso "Consulta confirmada!" |
| 8 | OK: chooseRelocation com o profissional escolhido; aviso "Pedido enviado!" |
| 9 | OK: convite aparece; "Agora não" grava adiamento; "Avaliar agora" abre a tela |
| 10 | OK: aviso sem estrelas; nota e comentário gravados; tela de agradecimento |

Não testados (baixo risco, só exibição): 11, 12, 13 e o fluxo de SMS de "Trazer consultas do site".
