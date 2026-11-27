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
