# Como funciona o SCARA A3 no MATLAB

O robô tem duas juntas para deslocar a ponta da caneta sobre a folha. **J1** é o ombro e gira o braço em relação à base. **J2** é o cotovelo e gira o antebraço em relação ao braço. Da junta J1 a J2 são 245 mm. De J2 até a caneta são 250 mm. O servo da ponta levanta o carro por baixo com uma alavanca. Ao liberar o carro, a caneta desce por gravidade.

## Da figura ao movimento

1. O desenho vira uma série de pontos na folha. Cada ponto informa a posição X/Y e a altura pedida da ponta. A demonstração usa 0 mm para escrita e 5 mm para passar de um traço a outro.
2. A **cinemática inversa** calcula os ângulos de J1 e J2 para a ponta alcançar cada ponto. A tabela do levante associa a altura da caneta à rotação da alavanca.
3. O **Simulink** atualiza as juntas e o carro a cada 10 ms no tempo simulado. O modelo usa uma resposta simplificada com velocidade limitada. Quando a alavanca desce e libera o carro, a caneta pode cair até a folha.
4. A **cinemática direta** calcula a posição da ponta a partir dos ângulos simulados, e o visor deixa um traço quando a ponta está em contato. No modo ROS 2, o MATLAB também publica as posições para que o RViz2 visualize o movimento.

## Onde mexer

| Se o objetivo for… | Abra… |
|---|---|
| Entender ou ajustar a sequência de pontos do quadrado e do círculo | `ros2/scara_a3_description/paths/demo.csv` |
| Consultar medidas, tempo de amostragem e parâmetros da simulação | `scara_config.m` |
| Converter posição da folha em ângulos ou calcular a posição a partir dos ângulos | `scara_ik.m` e `scara_fk.m` |
| Entender a resposta simulada das juntas e a queda da caneta | `scara_step.m` |
| Inspecionar os corpos e as juntas no Simscape Multibody | `scara_montagem('inspecionar')`. A árvore vem de `Montagem_CAD.urdf`. |
| Entender o que o MATLAB envia e recebe pelo ROS 2 | `scara_session.m` |

O diagrama de controle e a montagem mecânica podem ser abertos separadamente. O primeiro calcula o movimento e registra os sinais. A montagem Multibody usa os movimentos calculados para mostrar os componentes em 3D. Ambos representam a revisão coplanar com o braço sem a aba lateral de impressão.

## O que falta

| Etapa | Evidência necessária |
|---|---|
| Validar o pacote atualizado no MATLAB | Rodar `scara_selftest` e abrir a demo local. A geometria e a trajetória já foram conferidas por cálculo independente em Python. |
| Validar o Multibody | Importar a montagem e conferir a reprodução das juntas e da caneta no explorador 3D. |
| Validar o ROS 2 no seu ambiente, se for usar | Conferir a chegada de estados ao RViz2 e rodar o teste de ida e volta com `draw_demo`. |
| Fazer a simulação acompanhar a máquina real | Receber telemetria do ESP32-S3, converter as leituras dos MT6701 em ângulos calibrados e comparar as poses medidas com as simuladas. |

O próximo marco do MATLAB é validar os dois modelos locais. Para estudar controle de ganho, torque ou erro de trajetória na máquina, use os dados que vierem da bancada. A simulação atual move corpos rígidos com uma resposta simplificada, e as posições publicadas em `/scara_sim/` são estados do simulador.

[Consulte os comandos do pacote](00_MANUAL_DE_COMANDOS.md).
