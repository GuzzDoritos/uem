SIMULADOR DE ESCALONAMENTO DE PROCESSOS
Sistemas Operacionais - UEM

1. REQUISITOS
   Python 3.8 ou superior. Não há bibliotecas externas nem compilação.

2. EXECUÇÃO
   Dentro da pasta do simulador:

     python main.py <entrada> <algoritmo> [quantum] [-v]

   (no Linux, usar "python3" caso "python" não exista)

3. PARÂMETROS
   <entrada>     arquivo de texto com os processos
   <algoritmo>   fcfs  Primeiro a chegar, primeiro servido (não preemptivo)
                 rr    Round-Robin (preemptivo)
                 srtn  Menor tempo restante (preemptivo)
   quantum       em ciclos de clock; obrigatório no rr, não usado nos demais
   -v            mostra os eventos e o uso da CPU

   Exemplos:
     python main.py entradas/exemplo.txt fcfs
     python main.py entradas/exemplo.txt rr 4 -v
     python main.py entradas/exemplo.txt srtn

4. FORMATO DA ENTRADA
   Um processo por linha (linhas em branco são ignoradas):

     <CI>: <TCPU1>, <TES1>, <TCPU2>, ..., <TCPUn>

   CI >= 0; os demais valores >= 1; a linha começa e termina com surto de CPU.
   Os processos são numerados (P1, P2, ...) pela ordem das linhas.

5. CONVENÇÕES DA SIMULAÇÃO
   - Uma CPU; troca de contexto e interrupções não têm custo.
   - O primeiro ciclo é o 0.
   - E/S: várias podem ocorrer em paralelo (não há fila de dispositivo). Um
     processo que usa a CPU nos ciclos 0 a 2 e faz 9 ciclos de E/S fica
     bloqueado nos ciclos 3 a 11 e fica pronto no ciclo 12.
   - Entrada na fila de prontos no mesmo ciclo: primeiro os recém-chegados,
     depois os que terminaram a E/S, por último o processo preemptado. Dentro
     de cada grupo vale a ordem do arquivo.
   - Round-Robin: o quantum recomeça a cada vez que o processo recebe a CPU.
     Se não houver outro pronto, o processo continua executando.
   - SRTN: compara o tempo restante do surto de CPU atual e só preempta se
     houver um processo pronto com tempo estritamente menor. Entre empatados,
     vale a ordem da fila.

6. MÉTRICAS
   Vazão                processos concluídos / total de ciclos
   Total de ciclos      do ciclo 0 até o término do último processo
   Resposta             chegada até a primeira execução
   Retorno              chegada até o término
   Espera               ciclos na fila de prontos
   Uso da CPU           ciclos ocupados / total de ciclos
   Trocas de contexto   mudanças do processo que usa a CPU (não conta o
                        primeiro a executar)

7. EXPERIMENTOS
     python experimentos.py

   Gera as entradas em entradas/geradas/, executa FCFS, SRTN e Round-Robin com
   quantum 1, 2, 4, 8, 16, 32 e 64, imprime as médias e grava
   resultados/medias.csv (sobrescrito a cada execução).

   Para apenas gerar as entradas:
     python gerar_entradas.py

   São 10 arquivos por cenário, com 50 processos cada. Cada processo tem de 3 a
   8 surtos de CPU, e o intervalo entre chegadas vai de 0 a 10 ciclos.

     Cenário   Surto de CPU   E/S        Composição
     cpu       20 a 60        1 a 10     só CPU-bound
     io        1 a 5          10 a 40    só I/O-bound
     misto     conforme o tipo           metade de cada

   A semente é fixa: os arquivos gerados são sempre os mesmos. Para mudar as
   quantidades, altere as constantes no início de gerar_entradas.py; para os
   valores de quantum, a lista CONFIGURACOES de experimentos.py.

8. TESTES
     python testes.py

9. ARQUIVOS
   main.py            linha de comando
   processo.py        processo e leitura da entrada
   simulador.py       laço de clock
   escalonadores.py   algoritmos
   metricas.py        métricas e impressão
   gerar_entradas.py  gerador de entradas
   experimentos.py    execução de todos os testes do relatório
   testes.py          testes do simulador
   entradas/          arquivos de entrada
   resultados/        médias dos experimentos
