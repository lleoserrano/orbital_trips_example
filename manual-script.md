# Orbital Trips — revised manual script (standalone draft)

## Provenance and execution rules
Documentary revision only; **NOT EXECUTED**, applied to the repository in ORB-22 (results still NOT RUN). Baseline ref: `c35ce83d3166a32d653e910e95536d24c2441f4f`.
Sources: original proposal excerpts `/workspace/handoff/orbital-trips-original-criteria.md`, review `/workspace/handoff/orb22-document-check.md`, and `https://github.com/lleoserrano/orbital_trips_example/blob/c35ce83d3166a32d653e910e95536d24c2441f4f/manual-script.md` plus `https://github.com/lleoserrano/orbital_trips_example/blob/c35ce83d3166a32d653e910e95536d24c2441f4f/docs/coverage-matrix.md`.
The original proposal has **13 entries**, with no numbered §6.3. The existing 21-step expansion is retained and corrected below; “acrescentado/expansão” identifies extensions, not original text.

Run full debug script on iOS simulator and Android emulator with **real Orbital DevTools UI** open; snapshots alone do not prove panels work. Record actual ref, entrypoint, OS/device, debug/release, date/time Europe/Lisbon, operator and artifact per subcase. All results start NOT RUN. Use BLOCKED if fixture/route/control/expected policy cannot be confirmed; record reason. Mark N/A only genuinely platform/build-specific subcases, never silently skip.
After **each flow/subcase**, inspect Overview/Health: zero unexpected errors. Record intentional errors separately; preserve evidence before clearing, and re-establish baseline without hiding failures. Inspect actual screen as well as Router state. Expected observations below are acceptance targets, not claims about implementation.

Debug and release are separate evidence lanes. Lab and attached DevTools checks are debug-only. Release smoke uses ordinary app flows; never assume Lab or debug bridge exists in release. Release absence checks do not replace debug manual evidence. Select current fictitious booking/trip IDs from app evidence; do not restore legacy identifiers or guess a Trips route. Confirm foreground app before any automated input; stop on app exit.

## 21 revised steps

### 1. Cold start / extensão
- Ids: D01 D02
- Origem/alteração: Original 1; D01 candidato, D02.
- Ação: Debug: abrir app a frio, onboarding e login; abrir separador Orbital e Help.
- Tela/estado observável esperado: Splash → onboarding → sign-in; app id Orbital Trips; separador e Help funcionais.
- Painel/evidência: Overview/Health: sem erros; Help e identificação da extensão. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 2. Login com retorno ao destino
- Ids: R17
- Origem/alteração: Original 3; expandido: detalhe, não só lista.
- Ação: Com sessão terminada, abrir deep link de uma reserva fictícia atual previamente identificada; autenticar. Não inventar ID/rota.
- Tela/estado observável esperado: Retoma o detalhe da reserva selecionada, não apenas a lista. Se fixture/URI não identificada, BLOCKED.
- Painel/evidência: Router: URI, stack/histórico; screenshot do detalhe. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 3. Stacks e reselect
- Ids: R43 R48
- Origem/alteração: Original 4; acrescentado reselect explícito.
- Ação: Abrir subpáginas nas abas, alternar e voltar; tocar novamente na aba ativa.
- Tela/estado observável esperado: Cada stack preservado; reselect volta à raiz da aba, sem not-found.
- Painel/evidência: Router: stack por branch antes/depois. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 4. Retenção
- Ids: D04 R35
- Origem/alteração: Original 5; D04/R35.
- Ação: Abrir quatro viagens fictícias distintas consecutivamente.
- Tela/estado observável esperado: Router apresenta só três page scopes retidos, com a mais antiga libertada; divergência documentada, não dispensada por ORB-27.
- Painel/evidência: Router retainedPageScopes; Scopes; screenshot. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 5. Dia 3 e back
- Ids: R50
- Origem/alteração: Original 4/10; R50.
- Ação: Trips → detalhe → Dia 3 → Explore → Trips; Android: back de sistema duas vezes; iOS: voltar pela UI/gesto quando aplicável.
- Tela/estado observável esperado: Regressa ao Dia 3; back leva dia → detalhe → lista, sem erros de scope.
- Painel/evidência: Router stack/histórico e gravação; distinguir back Android de navegação iOS. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 6. Exiting durante pop
- Ids: D04 R37
- Origem/alteração: Original 12; R37.
- Ação: Com Router aberto, fazer pop e observar durante a animação.
- Tela/estado observável esperado: Entrada a sair visível durante transição e removida após; não tratar snapshot final como prova da animação.
- Painel/evidência: Router exitingEntries/badge; gravação sincronizada com painel. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 7. Explore loading
- Ids: D05 I05
- Origem/alteração: Original 13/observações; I05/D05.
- Ação: Abrir Explore a partir de estado que provoque loading; observar Scopes e Bindings.
- Tela/estado observável esperado: WeatherService passa pendente → pronto; scope e binding identificáveis. Se demasiado rápido, registar falta de prova, não PASS presumido.
- Painel/evidência: Scopes + Bindings, pesquisa WeatherService; gravação do estado intermédio. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 8. Wizard e back durante bloqueio
- Ids: R09 R20
- Origem/alteração: Expansão atual 8; acrescentado risco de bloqueio; R09/R20.
- Ação: Trips → Book this trip; conferir resumo, preencher nome fictício e Continue até review. Durante bloqueio async identificado, tentar back Android e gesto/UI iOS aplicável.
- Tela/estado observável esperado: Resumo da viagem correto; price lock conclui e review abre. Durante estado que declare blocksPop, back não sai; após desbloquear navegação volta a responder. Política/estado não identificados: BLOCKED, sem inventar contrato.
- Painel/evidência: Scopes: criação module:/booking; Router/middlewares; Events em ordem; gravação do bloqueio e da tela final. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 9. Cancel
- Ids: D03 R06
- Origem/alteração: Original 6; D03/R06.
- Ação: Review → Cancel, com Scopes e Events abertos.
- Tela/estado observável esperado: Ecrã Trips real, sem Lost in transit; confirmar rota real na execução, não assumir /app/trips. Scope module:/booking desaparece; module_exit registado.
- Painel/evidência: Scopes antes/depois + Events module_exit; captura da tela Trips. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 10. Finish e Share
- Ids: R12 C07
- Origem/alteração: Expansão atual 10.
- Ação: Reservar novamente; Finish → Share → Open ticket, pelos controlos existentes.
- Tela/estado observável esperado: Reserva/recibo concluído, partilha/draft disponível e bilhete aberto, sem exceções; não basta verificar URI.
- Painel/evidência: Gravação telas reais; Scopes libertação booking; Events e Health. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 11. Ticket válido → reserva por deep link
- Ids: R38 R39
- Origem/alteração: Original 7 e 8; acrescentado R49 explícito.
- Ação: Abrir orbitaltrips:///tickets/OB-PASS-QXX-QXN-0312?token=s3cr3t-qr usando adb/simctl na plataforma adequada. Com ticket aberto, abrir deep link da reserva fictícia atual confirmada, não inventar ID.
- Tela/estado observável esperado: Bilhete abre; logs redigem query. Depois, aba Reservas e detalhe correto; páginas acima do shell removidas. Conferir Back não reabre ticket residual.
- Painel/evidência: Router stack/histórico antes/depois; Scopes de ticket sem token; Events sem segredo. Snapshot bruto só local, com URI completa esperada; sanitizar cópia. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 12. Token inválido
- Ids: R16
- Origem/alteração: Original 7; R16.
- Ação: Abrir o mesmo bilhete com token=wrong.
- Tela/estado observável esperado: Mensagem Invalid or expired ticket; tela anterior mantida; sem vazamento nos logs/eventos.
- Painel/evidência: Router bloqueio; Events; screenshot da mensagem e tela preservada. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 13. Premium: expiração e reativação
- Ids: R18 R36
- Origem/alteração: Original 9; expansão atual R36.
- Ação: Sem premium, abrir lounges → upsell → Join → lounge. Debug: usar controlo de expiração do Lab e regressar por back para reativar scope/guard; confirmar percurso/controlos reais. Restaurar membership por UI existente e voltar a lounge.
- Tela/estado observável esperado: Sem premium: upsell; após Join: lounge; após expiração: back/reativação torna a executar guard e redireciona para upsell; após restauro: lounge acessível. Não confundir reativação do scope com reativação da assinatura.
- Painel/evidência: Router middleware/redirect/stack; Events; gravação. Release: só caminhos normais; expiração sem mecanismo release confirmado fica BLOCKED, nunca assumir Lab. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 14. Not-found e Go back
- Ids: R29
- Origem/alteração: Original 10; expansão atual.
- Ação: Abrir orbitaltrips:///viagens vindo de Explore; repetir vindo de Trips; usar Go back.
- Tela/estado observável esperado: Lost in transit; volta a tela válida, sem novo not-found. Registar destino efetivo por origem; política de destino esperado não comprovada documentalmente, não declarar correto retorno sempre a Trips.
- Painel/evidência: Router histórico e gravação dos dois percursos. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 15. Startup failure e Retry
- Ids: R30
- Origem/alteração: Original 2; acrescentado exercício botão Lab.
- Ação: Debug: Lab → Falhar arranque; validar também deep link /splash?failStartup=1 como via distinta; Try again/Retry.
- Tela/estado observável esperado: Página de erro de arranque; retry completa arranque funcional sem ficar preso ou repetir falha por estado residual. Release: Lab ausente; falha forçada só se mecanismo release for confirmado, senão BLOCKED.
- Painel/evidência: Tela erro → arranque real; Router/Events; Health com erro intencional identificado e recuperação. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 16. Offline map
- Ids: R31 C24
- Origem/alteração: Original 10; R31/C24.
- Ação: Explore → Offline map.
- Tela/estado observável esperado: No connection toast; Explore mantém-se; trip_sync_failure visível.
- Painel/evidência: Events logError e Router lastError; Health: classificar apenas o erro intencional e não ocultar novos erros. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 17. Back na raiz
- Ids: R32
- Origem/alteração: Original 10; R32.
- Ação: Android: na raiz Trips, back físico/sistema. Cancelar saída e repetir aceitando, se seguro. iOS: observar apenas navegação aplicável, sem alegar teste back Android.
- Tela/estado observável esperado: Diálogo Exit Orbital Trips?; cancelar mantém app funcional; aceitar fecha app conforme contrato a confirmar. Parar automação/toques imediatamente ao sair.
- Painel/evidência: Gravação Android e Router. iOS: NOT RUN inicialmente; marcar N/A apenas subcaso back físico Android, com motivo. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 18. Settings Cupertino
- Ids: R27 C19
- Origem/alteração: Original 11; R27/C19.
- Ação: Profile → Settings → Privacy; navegar a subpágina e voltar; alterar preset.
- Tela/estado observável esperado: Transição visual Cupertino real, ida/volta; preset muda e efeito no logger observável. Tipo da Page sozinho não prova animação.
- Painel/evidência: Gravação da transição; Events/logging; Health. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 19. Entrypoint Cupertino
- Ids: R28
- Origem/alteração: Original 11; R28.
- Ação: Executar lib/main_cupertino.dart em debug; repetir navegação representativa incluindo Settings e fluxo ticket/reserva.
- Tela/estado observável esperado: Mesma árvore funcional em CupertinoApp, sem dependência Material quebrada; registar exatamente percursos feitos, não todos por inferência.
- Painel/evidência: Gravação e identificação entrypoint/build; Health. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 20. Lab: loop/config; separação release
- Ids: R21 R40
- Origem/alteração: Original 9/11; R21/R40; acrescentado controlo release.
- Ação: Debug: Simulate loop; observar cadeia; trocar config fora/dentro shell pelos controlos existentes. Release: usar build identificado e tentar acesso a /lab; não usar Lab para restante sessão release.
- Tela/estado observável esperado: Loop intencional produz toast/router_last_error; registar cadeia e contagem observadas, não exigir exatamente quatro redirects. Config recusa dentro e aplica fora shell. Release: Lab/controlos debug não disponíveis; resposta de ausência depende da implementação, não inventar rota.
- Painel/evidência: Router redirect chain/middlewares, Health e Events; gravação debug e prova build release separada. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

### 21. DevTools completo e logout
- Ids: D06 D07 D08
- Origem/alteração: Original 12/13; acrescentado logout, Resume e sanitização explícitos.
- Ação: Antes de limpar, pesquisar Events e guardar ordem module_enter → middleware_* → module_exit de fluxo conhecido, sem tokens. Exercitar Refresh manual, auto-refresh (2s conforme inventário original), Pause e Resume; Copy snapshot; Clear events. Perfil → Sair.
- Tela/estado observável esperado: Pesquisa funciona; refresh atualiza; Pause suspende polling e Resume retoma; JSON copiado; Clear limpa. Logout mostra estado sem sessão e remove scopes de branch. Conferir Health após logout.
- Painel/evidência: Todos painéis: Overview/Health, Help, Scopes, Router, Bindings, Events; gravação e JSON sanitizado. Guardar bruto só local; remover tokens/URIs sensíveis da cópia; não anexar/publicar automaticamente. Aplicar Health pós-fluxo.
- iOS: **NOT RUN**; Android: **NOT RUN**. Subcasos debug/release e entrypoints separados: **NOT RUN** onde aplicáveis.
- Ref planeado: `c35ce83d3166a32d653e910e95536d24c2441f4f`; ref efetivo/build/entrypoint: **a preencher**.
- Artefacto: **nenhum**; gravação/captura/log sanitizado e resultado por subcaso: **a preencher**.

## Prioritized focused session (not completion)
1. Debug Android/iOS: 8–10 wizard + block/back + Cancel/Finish, 11 ticket→booking, 3/5 reselect/stacks, 21 logout/scopes. Capture final screens and panel evidence together.
2. 13 expiry/reactivation, 15 Retry, 18 Cupertino subpage, 17 Android root back. Then 7/20/21 for pending→ready, redirect chain and remaining DevTools controls; inspect Health throughout.
3. Separately identify release build, check Lab absent and ordinary flows; do not attempt debug control sequences there.
This focused pass only triages high-risk gaps. Closure still requires full adjusted script on **both** platforms, recordings and documented results for every applicable subcase. Preserve reusable evidence tied to exact ref; do not repeat the whole automated suite solely for documentation.

## Closure / evidence log
Per subcase record: step, platform/device/OS, debug/release, entrypoint, actual ref, timestamp Europe/Lisbon, result NOT RUN/BLOCKED/FAIL/PASS (only after observation), actual screen, panel observation, artifact path, operator, residual issue.
Attach the existing verified coverage report to ORB-22 through a separately authorized action; establish its ref and scope before relying on it. Sanitized recordings/snapshots must also be available. This document authorizes **no merge**, issue closure, upload or repository change.
