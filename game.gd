extends Node2D

@onready var terrain = $TileMapLayer

# Parametry liniowego generatora kongruencyjnego (LCG)
#const constM = int(pow(2,20))
var M = 1056000
var A = 661
var C = int((3 - sqrt(3)) / 6.0 * M)
var seed = M / 3;

# Called when the node enters the scene tree for the first time.
func _ready():
	generate_terrain()
	lemat_check()
	power_check()
	additional_condition_check()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#for search_m_modify in range(2000,10000):
		#M = constM + search_m_modify
		#C = int((3 - sqrt(3)) / 6.0 * M)
		#print(search_m_modify)
		#for serach_a in range(1,1000):
			#A = serach_a
			#if lemat_check() and power_check() and additional_condition_check():
				#print("MAMY TO")
				#print(M)
				#print(A)
				#get_tree().quit()
	pass

# Sprawdzenie warunków uzyskania maksymalnego okresu liniowego generatora mieszanego
func lemat_check():
	var flag_1 = false
	if gcd(C,M) == 1:
		flag_1 = true
		print("Warunek 1 spełniony")

	var flag_2 = false
	var liczby_pierwsze = sito_eratostenesa(1000)
	for p in liczby_pierwsze:
		if M%p == 0 and (A-1)%p == 0:
			flag_2 = true
			print("Warunek 2 spełniony")
			break

	var flag_3 = true
	if M%4 == 0 and !(A-1)%4 == 0:
		flag_3 = false
	if flag_3:
		print("Warunek 3 spełniony")

	if flag_1 and flag_2 and flag_3:
		print("Lemat spełniony")
		return true

func gcd(a,b):
	while b!=0:
		var temp = b
		b = a % b
		a = temp
	return a

func sito_eratostenesa(n: int) -> Array:
	var primes = []
	var is_prime = []

	for i in range(n + 1):
		is_prime.append(true)

	is_prime[0] = false
	is_prime[1] = false

	for i in range(2, n + 1):
		if is_prime[i]:
			primes.append(i)
			for j in range(i * i, n + 1, i):
				is_prime[j] = false

	return primes

func power_check():
	var power = 0
	for s in range(10):
		s += 1
		if int(pow((A - 1),s))%M == 0:
			power = s
			break

	if power<4:
		print("Moc mniejsza niż 4:" + str(power))
		return false
	else:
		print("Moc ciągu losowego:" + str(power))
		return true

func additional_condition_check():
	if M >= pow(2,20):
		print("Warunek spełniony: m>=pow(2,20)")
		return true
	else:
		print("Warunek niespełniony: m>=pow(2,20)")
		return false

#Liniowy generator mieszany liczb pseudolosowych
func generator():
	seed = (A * seed + C) % M
	return float(seed) / M #normalizacja do zakresu [0,1]

func get_tile_type(value : float) -> Vector2i:
	if value < 0.3:
		return Vector2i(0, 0) # żółty
	elif value < 0.6:
		return Vector2i(0, 1) # niebieski
	elif value < 0.9:
		return Vector2i(2, 2)  # zielony
	else:
			return Vector2i(1, 1)  # czerwony

func generate_terrain():
	for cell in terrain.get_used_cells():
		var value = generator()
		var tile_type = get_tile_type(value)
		terrain.set_cell(cell,2, tile_type)
