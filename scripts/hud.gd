extends CanvasLayer
## HUD - Displays player stats (health, stamina, bullets, mana)

@onready var health_bar: ProgressBar = $Container/HealthBar
@onready var stamina_bar: ProgressBar = $Container/StaminaBar
@onready var bullet_bar: ProgressBar = $Container/BulletBar
@onready var mana_bar: ProgressBar = $Container/ManaBar

@onready var health_label: Label = $Container/HealthBar/Label
@onready var stamina_label: Label = $Container/StaminaBar/Label
@onready var bullet_label: Label = $Container/BulletBar/Label
@onready var mana_label: Label = $Container/ManaBar/Label
@onready var coin_label: Label = get_node_or_null("CoinCounter/CoinLabel")
@onready var xp_label: Label = get_node_or_null("XPCounter/XPLabel")
@onready var shield_label: Label = get_node_or_null("ShieldCounter/ShieldLabel")

# Stamina bar color states
var stamina_color_normal := Color(0.6, 0.9, 0.2, 1)  # Green
var stamina_color_exhausted := Color(1.0, 0.85, 0.2, 1)  # Yellow
var is_exhausted: bool = false

var mana_color_normal := Color(0.2, 0.4, 1, 1)  # Blue
var mana_color_cooldown := Color(0.4, 0.3, 0.5, 1)  # Purple/gray when on cooldown
var is_magic_on_cooldown: bool = false
var magic_cooldown_timer: float = 0.0
const MAGIC_COOLDOWN_DURATION: float = 5.0  # Match GameConfig.MAGIC_COOLDOWN

var coins: int = 0
var xp: int = 0
var shields: int = 3
var wood: int = 0
var stone: int = 0
var spider_silk: int = 0

func _ready() -> void:
	# Set initial colors
	update_stamina_color(false)
	update_mana_color()  # Initialize mana bar color
	
	# Initialize counters
	update_coin_display()
	update_xp_display()
	update_shield_display()
	
	# Find player and connect to signals
	call_deferred("connect_to_player")

func _process(delta: float) -> void:
	# Update mana bar color during cooldown
	if is_magic_on_cooldown:
		magic_cooldown_timer += delta
		if magic_cooldown_timer >= MAGIC_COOLDOWN_DURATION:
			magic_cooldown_timer = MAGIC_COOLDOWN_DURATION
			is_magic_on_cooldown = false
		update_mana_color()  # Continuously update color during cooldown

func connect_to_player() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.stats_changed.connect(_on_player_stats_changed)
		player.exhaustion_changed.connect(_on_player_exhaustion_changed)
		player.magic_cooldown_changed.connect(_on_player_magic_cooldown_changed)
		player.shields_changed.connect(_on_player_shields_changed)
		player.wood_changed.connect(_on_player_wood_changed)
		player.stone_changed.connect(_on_player_stone_changed)
		player.spider_silk_changed.connect(_on_player_spider_silk_changed)

func update_stamina_color(exhausted: bool) -> void:
	is_exhausted = exhausted
	var style: StyleBoxFlat = stamina_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if not style:
		# Create new style if it doesn't exist
		style = StyleBoxFlat.new()
		style.corner_radius_top_left = 3
		style.corner_radius_top_right = 3
		style.corner_radius_bottom_right = 3
		style.corner_radius_bottom_left = 3
	
	# Set color based on exhaustion state
	if exhausted:
		style.bg_color = stamina_color_exhausted
	else:
		style.bg_color = stamina_color_normal
	
	# Apply the style
	stamina_bar.add_theme_stylebox_override("fill", style)

func _on_player_stats_changed(health: float, stamina: float, bullets: int, mana: float) -> void:
	# Update bars
	health_bar.value = health
	stamina_bar.value = stamina
	bullet_bar.value = bullets
	mana_bar.value = mana
	
	# Update labels
	health_label.text = "HP: %d" % int(health)
	stamina_label.text = "STA: %d" % int(stamina)
	bullet_label.text = "AMMO: %d" % bullets
	mana_label.text = "MP: %d" % int(mana)
	
	# Fallback: Update color based on stamina value
	# Yellow if stamina is 0, green if stamina >= 80
	if stamina <= 0 and not is_exhausted:
		update_stamina_color(true)
	elif stamina >= 80.0 and is_exhausted:
		update_stamina_color(false)

func _on_player_exhaustion_changed(exhausted: bool) -> void:
	# Change stamina bar color based on exhaustion state
	update_stamina_color(exhausted)

func _on_player_magic_cooldown_changed(on_cooldown: bool) -> void:
	is_magic_on_cooldown = on_cooldown
	if on_cooldown:
		magic_cooldown_timer = 0.0  # Reset timer when cooldown starts
	else:
		magic_cooldown_timer = MAGIC_COOLDOWN_DURATION  # Set to max when cooldown ends
	update_mana_color()

func update_mana_color() -> void:
	var style: StyleBoxFlat = mana_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if not style:
		# Create new style if it doesn't exist
		style = StyleBoxFlat.new()
		style.corner_radius_top_left = 3
		style.corner_radius_top_right = 3
		style.corner_radius_bottom_right = 3
		style.corner_radius_bottom_left = 3
	
	# Interpolate color based on cooldown progress
	if is_magic_on_cooldown and magic_cooldown_timer < MAGIC_COOLDOWN_DURATION:
		# Calculate progress (0.0 = start of cooldown, 1.0 = end of cooldown)
		var progress = magic_cooldown_timer / MAGIC_COOLDOWN_DURATION
		# Lerp from cooldown color to normal color
		style.bg_color = mana_color_cooldown.lerp(mana_color_normal, progress)
	else:
		# Normal color when not on cooldown
		style.bg_color = mana_color_normal
	
	# Apply the style
	mana_bar.add_theme_stylebox_override("fill", style)

func add_coins(amount: int) -> void:
	if amount <= 0:
		return  # Don't add 0 or negative coins
	
	coins += amount
	print("💰 HUD: Added ", amount, " coins. Total: ", coins)
	update_coin_display()

func update_coin_display() -> void:
	if coin_label:
		coin_label.text = str(coins)
	else:
		# Try to get the node if it wasn't found initially
		coin_label = get_node_or_null("CoinCounter/CoinLabel")
		if coin_label:
			coin_label.text = str(coins)
		else:
			print("⚠️ HUD: CoinLabel not found!")

func add_xp(amount: int) -> void:
	xp += amount
	update_xp_display()

func update_xp_display() -> void:
	if xp_label:
		xp_label.text = str(xp)
	else:
		# Try to get the node if it wasn't found initially
		xp_label = get_node_or_null("XPCounter/XPLabel")
		if xp_label:
			xp_label.text = str(xp)

func _on_player_shields_changed(shields_count: int) -> void:
	shields = shields_count
	update_shield_display()

func update_shield_display() -> void:
	if shield_label:
		shield_label.text = str(shields)
	else:
		# Try to get the node if it wasn't found initially
		shield_label = get_node_or_null("ShieldCounter/ShieldLabel")
		if shield_label:
			shield_label.text = str(shields)

func _on_player_wood_changed(wood_count: int) -> void:
	wood = wood_count
	# TODO: Update wood display when UI is added
	print("🪵 HUD: Wood count updated to ", wood)

func _on_player_stone_changed(stone_count: int) -> void:
	stone = stone_count
	# TODO: Update stone display when UI is added
	print("🪨 HUD: Stone count updated to ", stone)

func _on_player_spider_silk_changed(silk_count: int) -> void:
	spider_silk = silk_count
	# TODO: Update spider silk display when UI is added
	print("🕸️ HUD: Spider silk count updated to ", spider_silk)
