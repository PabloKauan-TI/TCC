import time
import json
import random
import threading
import paho.mqtt.client as mqtt

BROKER_HOST = "localhost"  # Ou o IP externo do Service rabbitmq-mqtt-public
BROKER_PORT = 1883
MQTT_USER = "admin"
MQTT_PASS = "P4bl01234"
TOTAL_SENSORS = 30         # Número de dispositivos simulados
MESSAGES_PER_SENSOR = 100  # 3.000 mensagens no total
DELAY_BETWEEN_MSGS = 0.05  # 50ms (20 msgs/s por sensor = 600 msgs/s global)

def simulate_sensor(sensor_id):
    client = mqtt.Client(client_id=f"sensor-tcc-{sensor_id:03d}")
    client.username_pw_set(MQTT_USER, MQTT_PASS)
    
    try:
        client.connect(BROKER_HOST, BROKER_PORT, 60)
        client.loop_start()
        
        for i in range(MESSAGES_PER_SENSOR):
            # Ajuste o payload conforme o JSON esperado pelo seu comando artisan mqtt:consume
            payload = {
                "terminal_id": (sensor_id % 5) + 1,
                "aparelho_id": sensor_id,
                "tensao": round(random.uniform(218.0, 224.0), 2),
                "corrente": round(random.uniform(0.5, 15.0), 3),
                "potencia": round(random.uniform(110.0, 3300.0), 2),
                "fator_potencia": round(random.uniform(0.85, 0.99), 2),
                "timestamp": int(time.time())
            }
            topic = f"energy/sensor/{sensor_id}"
            client.publish(topic, json.dumps(payload), qos=1)
            time.sleep(DELAY_BETWEEN_MSGS)
            
        client.loop_stop()
        client.disconnect()
    except Exception as e:
        print(f"[Sensor {sensor_id}] Erro: {e}")

if __name__ == "__main__":
    print(f"Iniciando tempestade IoT: {TOTAL_SENSORS} sensores x {MESSAGES_PER_SENSOR} msgs...")
    start = time.time()
    threads = []
    
    for s in range(1, TOTAL_SENSORS + 1):
        t = threading.Thread(target=simulate_sensor, args=(s,))
        threads.append(t)
        t.start()
        
    for t in threads:
        t.join()
        
    elapsed = time.time() - start
    total = TOTAL_SENSORS * MESSAGES_PER_SENSOR
    print(f"Concluído! {total} mensagens enviadas em {elapsed:.2f}s ({total/elapsed:.1f} msg/s).")