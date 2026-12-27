# Notas do playtest do Pântano

O desenvolvedor está jogando e anotando o que vê. Esta lista só registra. Nada daqui entra no jogo até ele pedir para fazer.

## 27/12/2026

1. **Fungo abaixado.** Com o chapéu fechado, o Fungo Cuspidor deve ficar invulnerável. A ideia é diversificar o combate: de perto não adianta bater, é preciso esperar ele abrir ou usar outra resposta.
2. **Plataformas do Pulo Duplo.** Há plataformas espalhadas que só se alcançam com o Pulo Duplo e estão vazias. Melhor pôr um inimigo atirando de cima delas, para o jogador querer subir e se vingar quando ganhar a habilidade.
3. **Cama do lado de fora.** Na Academia (M3), no terraço da entrada, há uma cama e uma estante ao ar livre. Cama em ambiente externo não faz sentido. Melhor criar um dormitório e colocar essas camas lá.
4. **Água da fonte.** No pátio da Academia, a água que aparece fora da bacia ficou feia: um retângulo escuro e duro, com quina reta, por baixo da fonte pintada. A fonte em si (`pantano_fonte.png`) já tem água na bacia. O retângulo vem do `StillWater` (`Polygon2D` de 128×27 px), que foi posto para a água cobrir o buraco do chão e acabou vazando para fora da pedra.
   **Proposta, ainda sem fazer:** a água que se vê passa a ser só a da pintura da fonte. O `StillWater` continua existindo para o frasco da Elowen ("Encher"), mas sem o retângulo. Se a bacia ainda mostrar o buraco, a fonte desce ou cresce até a borda de pedra cobrir o vão. Um brilho fino na superfície pintada pode mexer devagar, sem uma segunda lâmina de água.
5. **Caderno do Ivo.** O caderno está perto demais do Ivo e num lugar muito óbvio. Hoje ele fica no quarto do alto da Torre (M5), com a vela acesa, e o Ivo está na sala de aula da mesma torre, alguns andares abaixo. O quarto foi feito para ser visto de baixo, então o jogador encontra o Ivo e já vê onde o caderno está. O lugar novo ainda não foi escolhido: fica para quando o dev pedir para mudar.
