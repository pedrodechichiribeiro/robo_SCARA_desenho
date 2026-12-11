# SCARA A3 no MATLAB, Simulink e ROS 2

- [Manual rápido de comandos MATLAB](00_MANUAL_DE_COMANDOS.md)
- [Como funciona o projeto e o que falta validar](01_COMO_FUNCIONA.md)

Esta edição usa o **braço PETG coplanar sem a aba lateral de impressão**. A montagem parte do STEP coplanar de conferência, com o braço substituído pelo STEP final. As malhas do visor MATLAB, do Multibody e do ROS 2 vêm dessa montagem. No Windows, extraia todo o ZIP para uma pasta gravável e selecione-a em **Current Folder** do MATLAB.

A demonstração desenha um quadrado de 60 mm e um círculo de 64 mm de diâmetro. O ombro e o cotovelo movem a ponta no plano da folha. O SG90 gira a alavanca por baixo da haste do carro. Ao liberá-la, a caneta pode baixar pelo próprio peso. A montagem abre em 3D com rotação pelo mouse e zoom. A imagem abaixo foi renderizada a partir das mesmas malhas e de uma trajetória calculada fora do MATLAB.

![Braço coplanar sem a aba e montagem acima da folha A3 durante a demonstração](Montagem_SCARA.png)

## 1. Primeira execução no MATLAB

1. Extraia **toda** a pasta do ZIP em um diretório gravável. No MATLAB, coloque **Current Folder** na pasta que contém `scara_start.m`.
2. Execute os comandos abaixo. O primeiro monta o modelo, solicita uma simulação sem gráficos e verifica os resultados. O segundo inicia o desenho com o visor ligado. A demonstração tem **35,88 segundos de tempo simulado**.
3. Para rever o esquema pelo editor, abra `SCARA_A3.slx`, criado na pasta do projeto. Você pode abrir os blocos e acompanhar os sinais. O MATLAB devolve o histórico no objeto `r`.

```matlab
scara_selftest
r = scara_start('demo');
r.estado.Time(end)
```

Para trabalhar com os blocos mecânicos do Simscape Multibody, use `scara_montagem('inspecionar')` para abrir a montagem e `scara_montagem` para reproduzir o movimento. A importação e o diagrama editável são gerados localmente. [Guia da montagem mecânica](COMECE_AQUI.md)

O modo local usa MATLAB e Simulink em modo **Normal**. O visor usa os recursos gráficos do próprio MATLAB. Para gerar apenas o diagrama, execute `open_system(scara_build())`. Também acompanha o modelo nativo de texto `SCARA_A3_portatil.mdl`, com adaptador de S-function Level‑1 para leitura direta no editor. O comando `scara_start` cria o SLX com blocos Level‑2 da sua instalação e preserva as edições feitas em um SLX já criado.

| Bloco | O que observar |
|---|---|
| Alvo na folha | Posição pedida em X e Y na A3 e altura pedida da ponta. |
| Cinemática inversa | Ângulo de J1, ângulo relativo de J2 e rotação do horn a partir da liberação. |
| Juntas e levante | Resposta das juntas, folga inicial do acionamento, descida por gravidade e contato com a folha. |
| Montagem 3D e ROS 2 | Postura efetiva, contato da ponta, traço e telemetria. |
| Histórico | Cinco sinais por amostra em `r.estado.Data`, na ordem J1 (rad), J2 (rad), horn (rad), altura da ponta (m), velocidade vertical de queda livre (m/s). A velocidade interna volta a zero ao apoiar. |

## 2. Três formas de usar

| Comando no MATLAB | Origem dos movimentos | Saída |
|---|---|---|
| `scara_start('demo')` | Desenho interno | Visor MATLAB |
| `scara_start('demo_ros2',37)` | Mesmo desenho interno | Visor MATLAB e tópicos do ROS 2 |
| `scara_start('ros2',37)` | Alvos recebidos de um nó externo | Visor MATLAB e tópicos do ROS 2. A simulação continua até **Stop**. |

Os dois últimos modos exigem **ROS Toolbox** no MATLAB. A referência de integração é MATLAB R2024b com ROS 2 Humble, ou R2025a–R2026b com ROS 2 Jazzy, conforme a tabela da MathWorks. Você pode executar MATLAB no Windows 11 e o nó ROS 2 em Linux. Configure ambos para o mesmo domínio DDS, aqui **37**. O canal é a rede ROS 2 do computador. A placa ESP32-S3 e a conexão USB de flashing ficam fora desta etapa.

### Preparar o lado ROS 2 em Linux

Com ROS 2 Desktop, colcon e as dependências de `robot_state_publisher` e RViz2 instaladas, abra um terminal na pasta que contém este guia. Execute uma vez:

```bash
source /opt/ros/humble/setup.bash
mkdir -p ~/scara_ws/src
cp -r ros2/scara_a3_description ~/scara_ws/src/
cd ~/scara_ws
colcon build --packages-select scara_a3_description --symlink-install
```

Em **cada terminal ROS 2** que abrir depois, carregue o ambiente. Para Jazzy, substitua `humble` por `jazzy`.

```bash
source /opt/ros/humble/setup.bash
source ~/scara_ws/install/setup.bash
export ROS_DOMAIN_ID=37
```

### Ver a montagem e testar o caminho completo

1. No primeiro terminal ROS 2, execute `ros2 launch scara_a3_description view.launch.py`. O lançamento abre o RViz2, carrega as malhas CAD, assina os estados do Simulink e prepara o traço da caneta. A montagem assume a postura assim que chegam as primeiras mensagens.
2. No MATLAB, execute `scara_start('ros2',37)`. O robô inicia com a caneta erguida, aguardando o alvo. Para um computador com gráficos mais lentos, use `scara_start('ros2',37,false)` e observe pelo RViz2.
3. Em um segundo terminal ROS 2, execute `ros2 run scara_a3_description draw_demo`. O emissor espera pela comunicação de ida e de volta, envia os dois desenhos e confere a posição publicada. A mensagem **OK via ROS 2** depende de observar dois contatos, a ponta erguida no final e erro XY final inferior a 1 mm. Esse resultado testa o simulador no seu ambiente.
4. Para terminar, pressione **Stop** no Simulink e **Ctrl+C** no terminal do RViz2. Em execução sem interface, **Ctrl+C** no MATLAB interrompe a chamada. Reiniciar o lançamento limpa o histórico de tinta do RViz2. O visor MATLAB inicia limpo a cada execução.

Para inspecionar o retorno, use `ros2 topic echo /scara_sim/tip --once` ou `ros2 topic hz /scara_sim/joint_states`. A taxa nominal é 20 Hz. Se não houver descoberta entre as máquinas, confira o domínio, se DDS está restrito a localhost e se a interface e o firewall permitem descoberta na rede local. Durante o teste externo, evite duas fontes publicando comandos simultaneamente. Se o computador não acompanhar tempo real, use só o visor do RViz2 ou use o desenho interno com `demo_ros2`.

### Mover para um único ponto

Com o Simulink em `ros2`, o comando a seguir solicita **210 mm em X, 150 mm em Y e ponta 5 mm acima da folha**. Para baixar a caneta nesse mesmo ponto, repita com `z: 0.0`. Para deslocar sem escrever, eleve a caneta no ponto atual, observe a altura publicada e depois envie o próximo XY.

```bash
ros2 topic pub --once /scara_sim/target geometry_msgs/msg/PointStamped "{header: {frame_id: paper}, point: {x: 0.210, y: 0.150, z: 0.005}}"
```

| Tópico | Tipo ROS 2 | Sentido e unidades |
|---|---|---|
| `/scara_sim/target` | `geometry_msgs/msg/PointStamped` | Entrada em `paper`. X de 0 a 0,420 m, Y de 0 a 0,297 m e Z de 0 a 0,005 m. |
| `/scara_sim/joint_states` | `sensor_msgs/msg/JointState` | Saída nominal a 20 Hz. `j1`, `j2` e `horn_lift` em radianos e `pen_slide` em metros. |
| `/scara_sim/tip` | `geometry_msgs/msg/PointStamped` | Ponta calculada a partir do estado efetivo, em metros e no referencial `base_link`. |
| `/scara_sim/ink` | `visualization_msgs/msg/Marker` | Segmentos acumulados pelo nó auxiliar do RViz2 durante o contato. |
| `/tf`, `/tf_static` | `tf2_msgs/msg/TFMessage` | Transformações publicadas por `robot_state_publisher` durante o lançamento. |

`paper` tem origem no canto da borda **distante** que corresponde a X=0. X cresce ao longo dos 420 mm. Y cresce em direção à borda próxima do ombro. Z cresce para cima. A borda próxima está centrada a 148 mm de J1, com orientação de 40° na convenção do CAD. Os ângulos de junta são geométricos, medidos a partir de +X local. A bancada usa MT6701 I²C em J1 e J2, conforme o registro de andamento. Para comparar as leituras reais com a simulação, aplique os zeros e sentidos validados na bancada. O simulador mantém o último alvo válido quando chega um valor fora da área, um número inválido ou uma mensagem em outro referencial. O tempo das mensagens de retorno é o relógio ROS do nó. A dinâmica usa o tempo do Simulink.

## 3. O que a montagem representa

- Braço coplanar em PETG sem aba, antebraço em PETG-CF, base revisada, dois elos de 245 e 250 mm, guia G1, carro, mordentes, BIC, SG90, horn de cinco furos e alavanca R4. O CAD representa o eixo contínuo de J1 com 150 mm e 106,5 mm acima da base. J2 usa 150 mm no CAD de conferência. A origem local do antebraço fica 15,50 mm abaixo da origem do braço. A posição da BIC nos mordentes foi atualizada conforme a montagem coplanar, com a ponta na folha em escrita.
- `assets/horn.csv` preserva as 67 amostras do CAD de contato. O ângulo zero do simulador corresponde à posição de liberação, −10° na tabela original. A elevação chega a 5 mm após uma rotação de 16,249°. O horn e a alavanca giram em torno do eixo horizontal do SG90, enquanto o carro se desloca na vertical. O comando operacional vai da escrita a +5 mm dentro do curso mecânico de 10,60 mm da guia G1.
- O modelo discreto avança a cada 10 ms. As juntas acompanham referências com ganho proporcional e velocidade limitada. Adotei limites de simulação de 0,70 rad/s para J1/J2 e 1,8 rad/s para o horn. São parâmetros demonstrativos editáveis em `scara_config.m`. O carro cai sob gravidade, com contato unilateral inelástico na alavanca e apoio no papel. Nesse modelo a guia é ideal, sem atrito nem mola.
- A animação usa corpos rígidos. O visor informa a altura simulada da ponta. O curso de 5 mm pertence à demonstração. A folga e o curso físico dependem da flecha, da montagem e da calibração da caneta.
- Polias, motores e correias fornecem referências visuais. A maquete cinemática agrupa ferragens, usa envelopes para alguns componentes e dispensa a animação dos dentes ou das pistas dos rolamentos. O diagrama simula juntas e levante. Torque, corrente, PWM, força de escrita, tensão dinâmica das correias, atrito das guias e colisões gerais exigem modelos ou medições próprios. O pacote se comunica exclusivamente com os tópicos da simulação.

## 4. Verificações desta entrega

| Verificação executada fora do MATLAB | Resultado |
|---|---|
| Ida e volta entre folha, juntas, transformações URDF e ponta rígida | 5.185 posições da A3. Erro máximo XY de cerca de 2 × 10⁻¹⁶ m na cinemática, compatível com arredondamento numérico. |
| Comparação dos dois STEP da ponta | Ao aplicar a elevação de 5 mm e o giro calculado, os centros da BIC, carro, horn e alavanca coincidiram com o STEP levantado dentro de 0,000001 mm. |
| Reprodução independente da trajetória e das equações discretas | 3.589 estados, dois intervalos de escrita, ponta erguida entre as figuras e no final. Quadrado de 60,00 × 60,00 mm e raio observado do círculo entre 31,94 e 32,00 mm. |
| Montagem gráfica desta revisão | 96 componentes CAD em 18 grupos visuais. 240.829 triângulos comparados entre o arquivo MATLAB e os STL compartilhados pelos URDFs. |

A revisão teve verificação geométrica e execução independente da trajetória em Python. A execução do diagrama pelo motor Simulink, a importação no Simscape Multibody, a abertura do RViz2 e a troca DDS dependem do ensaio local. Use `scara_selftest` e `draw_demo` para verificar essas etapas na sua instalação.

Documentação de referência: [compatibilidade do ROS Toolbox](https://www.mathworks.com/help/ros/gs/ros-system-requirements.html), [bloco Level-2 MATLAB S-Function](https://www.mathworks.com/help/simulink/slref/level2matlabsfunction.html) e [robot_state_publisher](https://github.com/ros/robot_state_publisher).
