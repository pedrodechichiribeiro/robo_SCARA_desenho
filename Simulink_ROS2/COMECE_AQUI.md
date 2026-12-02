# Montagem mecânica do SCARA no Windows

Extraia a pasta inteira. Abra o MATLAB e selecione a pasta que contém scara_montagem.m em Current Folder. Execute na Command Window:

    scara_montagem

Requer MATLAB, Simulink, Simscape e Simscape Multibody. Na primeira execução o comando importa a árvore mecânica, cria a montagem e configura os quatro movimentos. Nas próximas execuções abre o modelo salvo. No Simulink use o explorador 3D do Simscape Multibody (Multibody Explorer ou Mechanics Explorer, conforme a versão) e o botão de ajuste de vista para enquadrar o conjunto. Abra os subsistemas dos corpos com clique duplo para inspecionar as geometrias. O modelo editável de reprodução é SCARA_A3_Mecanica.slx. A importação original fica em SCARA_A3_Importacao.slx.

Siga a cadeia base_link → j1 → arm → j2 → forearm. Na ponta há dois ramos: horn_lift gira a alavanca do servo e pen_slide desloca o carro. A folha permanece fixa à base. Os 17 grupos de malhas usam o CAD da revisão Q2 e da ponta G1. A árvore URDF fixa cada grupo visual ao seu corpo com uma junta rígida para identificar as geometrias no diagrama.

Os quatro movimentos são prescritos a partir dos estados da demonstração anterior do quadrado e do círculo. O curso e a relação horn–carro vêm da mesma tabela CAD. O contato é calculado antes da reprodução. O explorador mostra o mecanismo em movimento. Para visualizar a tinta na folha ou conectar ROS 2 ao vivo, use scara_start conforme LEIA_PRIMEIRO.md. A posição prescrita serve para inspeção cinemática; os valores de esforço do diagrama não foram calibrados para dimensionar motores.

Se a preparação dos atuadores falhar depois da importação, abra SCARA_A3_Importacao.slx para inspecionar a árvore e as peças. Envie o erro completo e a saída de ver para diagnosticar a etapa específica.
