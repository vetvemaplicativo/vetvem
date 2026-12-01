# Mapa de ícones · Telas complementares (Material → Phosphor)

Fonte: biblioteca oficial `phosphor-icons/core`, pasta `assets/duotone`
(exceto onde indicado). Todos os nomes abaixo foram conferidos na biblioteca
em 27/11/2026. Os ícones entram como função em `VvFn` (arquivo
`lib/app/theme/vv2/vv_icons.dart`); as telas usam `VvIcon(VvFn.xxx)`.

Os PNGs aceitam cor, então ações destrutivas continuam vermelho-escuro e os
destaques continuam na cor primária. Fora do escopo: os 12 ícones autorais de
espécies, Pix e bandeiras de cartão, e os ícones do PDF do prontuário (são da
biblioteca de PDF, não da tela).

## Reaproveitados (já existem no app)

| Função (`VvFn`) | Material hoje | Phosphor | Onde aparece |
|---|---|---|---|
| back | arrow_back_ios_new_rounded | caret-left | Cabeçalho de Avaliar e Prontuário |
| forward | chevron_right, chevron_right_rounded | caret-right | Ajuda, configurações, realocação |
| expand | expand_more | caret-down | Perguntas frequentes (fechada) |
| check | check | check | Seleções no cadastro de pet |
| location | location_on_outlined | map-pin | Endereço "Outro", configurações |
| navHome → addressHome | home_outlined | house | Endereço "Casa" |
| navConsults → calendarCheck | event_available_rounded | calendar-check | Confirmar novo horário |
| petFallback | pets | paw-print | Pet sem foto (troca o Material atual) |
| notifications | notifications_outlined | bell | Configurações (troca o Material atual) |

## Novos

| Função (`VvFn`) | Material hoje | Phosphor | Onde aparece |
|---|---|---|---|
| add | add, add_rounded | plus (regular) | Adicionar endereço, cartão, pet |
| increase / decrease | add_circle_outline / remove_circle_outline | plus-circle / minus-circle | Ano de nascimento do pet |
| edit | edit_outlined | pencil-simple | Editar pet, editar endereço, editar perfil |
| delete | delete_outline | trash | Remover pet, excluir endereço e cartão |
| camera | camera_alt, camera_alt_outlined | camera | Foto de perfil e do pet |
| gallery | photo_library_outlined | images | Escolher da galeria |
| email | email_outlined | envelope-simple | Editar perfil, Ajuda (enviar e-mail) |
| phone | phone_outlined | phone | Editar perfil |
| user | person, person_outline | user | Editar perfil, avatar na Avaliação |
| addressWork | business_outlined | buildings | Endereço "Trabalho" |
| calendar | calendar_today_outlined, calendar_month_outlined | calendar-blank | Datas nas folhas e alertas |
| birthDate | cake_outlined | cake | Nascimento do pet |
| otherVets | groups_rounded | users-three | Quer ver outros profissionais? |
| changeVet | person_search_rounded | user-switch | Escolher este profissional |
| relocation | swap_vert_rounded | arrows-left-right (regular) | Alerta de realocação na Início |
| refund | undo_rounded | arrow-counter-clockwise | Cancelar com estorno |
| close | close, close_rounded | x (regular, já existia) | Recusar horário, fechar |
| success | check_circle_rounded, check_circle_outline | check-circle | Avaliação enviada, Prontuário |
| collapse | expand_less | caret-up | Perguntas frequentes (aberta) |
| more | more_vert | dots-three-vertical (regular) | Menu do pet |
| logout | logout | sign-out | Sair da conta |
| card | credit_card_outlined, payment_outlined | credit-card | Métodos de pagamento |
| help | help_outline | lifebuoy | Ajuda e suporte |
| faq | quiz_outlined | question | Perguntas frequentes |
| privacy | privacy_tip_outlined | shield-check | Privacidade |
| terms | description_outlined | file-text | Termos de Uso |
| lock | lock_outline | lock-simple | Prontuário bloqueado, nota de registro |
| verified | verified_rounded | seal-check | Registro oficial VetVem |
| weight | monitor_weight_outlined | scales | Peso no prontuário |
| vaccine | vaccines_outlined | syringe | Vacinas no prontuário (reaproveita o arquivo já existente) |
| medication | medication_outlined | pill | Medicamentos no prontuário |
| notes | notes_rounded | notepad | Observações clínicas |
| attachment | attach_file_rounded | paperclip | Anexos do prontuário |
| addendum | add_comment_rounded | chat-circle-text | Complementos do prontuário |
| pdf | picture_as_pdf_rounded | file-pdf | Botão PDF do prontuário |

## Avaliação (estrelas)

| Função | Material hoje | Phosphor | Observação |
|---|---|---|---|
| ratingFilled | star_rounded | star (pasta `fill`) | Estrela cheia, cor da marca |
| ratingEmpty | star_outline_rounded | star (pasta `regular`) | Só contorno, cinza |

A estrela cheia (preenchida) e a vazia (contorno) continuam bem diferentes.
O leitor de tela segue anunciando "N de 5 estrelas" e o estado selecionado.

## Decisões (aprovadas por Ronald em 27/11/2026)

- "Escolher este profissional": `user-switch`.
- Alerta de realocação: `arrows-left-right`. As setas para cima e para baixo lembram "ordenar", que o app já usa na busca.
- Ajuda e suporte: `lifebuoy`. Perguntas frequentes: `question`.
- `plus`, `x`, `dots-three-vertical` e `arrows-left-right` usam a versão regular.
  O duotone desses quatro tem um quadrado de fundo que fica estranho em tamanho
  pequeno.
- Efeito em outras telas: o sino da Início (`notifications`), a patinha de pet
  sem foto (`petFallback`) e as estrelas do perfil do profissional
  (`ratingFilled`/`ratingEmpty`) também passaram a usar o Phosphor, porque usam
  as mesmas funções.

Geração: SVG oficial (`@phosphor-icons/core`) → PNG branco 32/64/96 px
(resvg), tingido no app com `BlendMode.srcIn`. Arquivos `phd_*.png` (duotone)
e `ph_*.png` (regular/fill) em `assets/icons/phosphor/`.
