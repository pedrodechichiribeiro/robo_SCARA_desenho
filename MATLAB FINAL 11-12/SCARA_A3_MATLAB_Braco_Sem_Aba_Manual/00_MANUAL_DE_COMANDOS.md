# Manual rápido do SCARA A3 no MATLAB

## Primeira vez no Windows

1. Extraia toda a pasta do ZIP para um local gravável. No MATLAB, selecione como **Current Folder** a pasta que contém `scara_start.m` e `Montagem_CAD.urdf`.
2. Feche versões antigas do SCARA que estejam abertas no Simulink. Em **Command Window**, rode `which scara_start -all`. O primeiro resultado deve apontar para a pasta extraída.
3. Rode os comandos abaixo, um de cada vez. O autoteste roda sem interface gráfica e imprime uma mensagem começando por `OK:` quando passa. A demonstração abre o diagrama e o visor e desenha um quadrado e um círculo.

```matlab
scara_selftest
r = scara_start('demo');
```

A simulação dura 35,88 segundos de tempo simulado. Para abrir o modelo de blocos e trabalhar nele, use `open_system(scara_build())`.

## Qual comando usar?

| Quero fazer isto | Comando no MATLAB | O que abre ou retorna |
|---|---|---|
| Conferir os produtos instalados | `ver` | Lista de versões e toolboxes. |
| Só abrir o diagrama de controle | `open_system(scara_build())` | Abre ou gera `SCARA_A3.slx` em Simulink. |
| Testar o modelo de controle sem visor | `scara_selftest` | Verifica a cinemática, roda a demo e confere os dois traços e o retorno elevado. |
| Ver o desenho simulado | `r = scara_start('demo');` | Visor MATLAB, diagrama e histórico em `r`. |
| Abrir só a montagem 3D de blocos | `scara_montagem('inspecionar')` | Abre ou gera `SCARA_A3_Importacao_Sem_Aba.slx`. |
| Ver a montagem 3D em movimento | `scara_montagem` | Abre ou gera `SCARA_A3_Mecanica_Sem_Aba.slx` e inicia a reprodução. |
| Publicar os estados da demo no ROS 2 | `scara_start('demo_ros2',37)` | Usa o desenho interno e publica estados no domínio DDS 37. |
| Receber alvos do ROS 2 | `scara_start('ros2',37)` | Inicia com a caneta erguida e aguarda alvos até você parar a simulação. |

Os modos locais de desenho e teste usam MATLAB e Simulink. Os dois comandos `scara_montagem` também requerem Simscape e Simscape Multibody. Os modos ROS 2 requerem ROS Toolbox. No Multibody, abra **Multibody Explorer** ou **Mechanics Explorer**, conforme a sua versão, e enquadre o robô para inspecionar a montagem.

## Ver os resultados de uma execução

O histórico contém tempo e cinco sinais por amostra. As três primeiras colunas são J1, J2 e alavanca em radianos. A quarta é a altura da caneta em metros. A quinta é a velocidade vertical em m/s.

```matlab
r = scara_start('demo');
t = r.estado.Time;
s = squeeze(r.estado.Data);
if size(s,1) ~= numel(t)
    s = s.';
end
figure
plot(t,1000*s(:,4))
xlabel('Tempo (s)')
ylabel('Altura simulada da caneta (mm)')
grid on
```

Para testar um ponto sem abrir o Simulink, calcule os ângulos para X = 210 mm, Y = 150 mm e caneta 5 mm acima da folha. A segunda saída da cinemática direta devolve o ponto no sistema da folha.

```matlab
q = scara_ik([0.210; 0.150; 0.005]);
rad2deg(q)
[pBase,pFolha] = scara_fk([q; 0.005]);
1000*pFolha
```

## Teste opcional com ROS 2 e RViz2

Se esta for a primeira execução do ROS 2, siga a preparação do workspace no guia detalhado. No terminal do ROS 2, com o workspace carregado, use este domínio e abra o RViz2. [Preparação do ROS 2](LEIA_PRIMEIRO.md#preparar-o-lado-ros-2-em-linux)

```bash
export ROS_DOMAIN_ID=37
ros2 launch scara_a3_description view.launch.py
```

No MATLAB, escolha `scara_start('demo_ros2',37)` para enviar o desenho interno ao RViz2. Para testar o caminho inverso, rode `scara_start('ros2',37)` e use o comando abaixo em **outro terminal ROS 2**, com o mesmo ambiente e domínio carregados.

```bash
ros2 run scara_a3_description draw_demo
```

O teste externo deve informar `OK via ROS 2` após confirmar dois traços, a ponta erguida no final e erro XY final de até 1 mm no simulador. Pressione **Stop** no Simulink para terminar o modo que recebe alvos e use **Ctrl+C** no terminal do RViz2 para fechar o lançamento.

## Se algo falhar

| Sintoma | O que verificar |
|---|---|
| MATLAB não encontra um comando ou abre a versão anterior | Confirme a pasta em **Current Folder** e rode `which scara_start -all` e `which scara_montagem -all`. |
| A montagem 3D não abre | Rode `ver` e confira se o Multibody aparece. Teste `scara_montagem('inspecionar')` primeiro para identificar se a falha está na importação ou na reprodução. |
| O RViz2 abre sem receber estados | Confirme o modo ROS 2 no MATLAB, o domínio 37 nos terminais e a saída de `ros2 topic echo /scara_sim/joint_states --once`. |
| É preciso diagnosticar um erro | Guarde o comando rodado, a mensagem completa e a saída de `ver`. |

Para entender o caminho dos sinais e o que ainda falta validar, consulte [01_COMO_FUNCIONA.md](01_COMO_FUNCIONA.md).
