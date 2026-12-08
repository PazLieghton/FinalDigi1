Voltímetro digital de tres canales con entradas RC, lectura BCD y salida VGA de 800 × 600.
Hice un custom wiring (Identico al del laboratorio para probar 3 canales)

<img width="375" height="490" alt="image" src="https://github.com/user-attachments/assets/b9378381-0a2e-4550-910d-1330512fd24f" />

(3 Potenciometros, 10k, resistencias todas a 10k) -> Joystick KY - 023 son dos potes

FINAL Electronica Digital 1 - Los codigos mandatorios que no se cambiaron son:
1 - Voltimetro\_toplevel
2 - ROM\_EP2C5
3 - acyiib -> El codigo de asignacion de pines es en acyiib\_impl
<img width="417" height="445" alt="image" src="https://github.com/user-attachments/assets/115d7bd9-576a-43eb-a0bb-8793262a0233" />

Altera Cyclone II EP2C5T144C8.

50 MHz -> dividido a 25 MHz en toplevel mandatorio

3.379.200 muestras (≈135 ms).


VIDEO:


https://github.com/user-attachments/assets/a6a64ea1-5c2a-430b-8204-06943bf06049



| Reloj de 50 MHz-> pin 17 |

| Canal 1: entrada / realimentación | 89 / 87 |

| Canal 2: entrada / realimentación | 88 / 74 |

| Canal 3: entrada / realimentación | 100 / 75 |

| VGA: HS / VS | 79 / 99 |

| VGA: R / G / B | 96 / 92 / 86 |

