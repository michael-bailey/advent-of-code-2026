import Config

config :logger, :default_formatter,
  format: "$dateT$time ($level)[$metadata] $message\n",
  metadata: [:module]
