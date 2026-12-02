extends Control

func _on_host_button_pressed():
	Network.host()

func _on_join_button_pressed():
	$IPBox.show()
	$ConnectButton.show()
	$IPBox.grab_focus()

func _on_connect_button_pressed():
	var ip = $IPBox.text.strip_edges()
	if ip == "":
		$IPBox.placeholder_text = "Type an IP first!"
		return
	Network.join(ip)

func _on_ip_box_text_submitted(_text):
	_on_connect_button_pressed()

func _on_exit_button_pressed():
	get_tree().quit()
