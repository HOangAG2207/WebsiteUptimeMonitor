package config

import (
	"fmt"
	"os"
	"strconv"
	"strings"

	"github.com/joho/godotenv"
)

type Config struct {
	Port               string
	GinMode            string
	DBHost             string
	DBPort             string
	DBUser             string
	DBPassword         string
	DBName             string
	DBSSLMode          string
	JWTSecret          string
	JWTExpiryHours     int
	CORSOrigins        []string
	AdminUsername      string
	AdminEmail         string
	AdminPassword      string
	CheckerWorkers     int
	CheckerTickSeconds int
}

func Load() *Config {
	_ = godotenv.Load()

	originsRaw := getEnv("CORS_ORIGINS", "http://localhost:5173,http://127.0.0.1:5173")
	origins := make([]string, 0)
	for _, o := range strings.Split(originsRaw, ",") {
		trimmed := strings.TrimSpace(o)
		if trimmed != "" {
			origins = append(origins, trimmed)
		}
	}

	return &Config{
		Port:               getEnv("PORT", "8080"),
		GinMode:            getEnv("GIN_MODE", "debug"),
		DBHost:             getEnv("DB_HOST", "localhost"),
		DBPort:             getEnv("DB_PORT", "5432"),
		DBUser:             getEnv("DB_USER", "uptime"),
		DBPassword:         getEnv("DB_PASSWORD", "uptime_secret"),
		DBName:             getEnv("DB_NAME", "uptime_monitor"),
		DBSSLMode:          getEnv("DB_SSLMODE", "disable"),
		JWTSecret:          getEnv("JWT_SECRET", "change-me-to-a-long-random-secret-key"),
		JWTExpiryHours:     getEnvInt("JWT_EXPIRY_HOURS", 24),
		CORSOrigins:        origins,
		AdminUsername:      getEnv("ADMIN_USERNAME", "admin"),
		AdminEmail:         getEnv("ADMIN_EMAIL", "admin@internal.local"),
		AdminPassword:      getEnv("ADMIN_PASSWORD", "admin123"),
		CheckerWorkers:     getEnvInt("CHECKER_WORKERS", 20),
		CheckerTickSeconds: getEnvInt("CHECKER_TICK_SECONDS", 5),
	}
}

func (c *Config) DSN() string {
	return fmt.Sprintf(
		"host=%s user=%s password=%s dbname=%s port=%s sslmode=%s TimeZone=UTC",
		c.DBHost, c.DBUser, c.DBPassword, c.DBName, c.DBPort, c.DBSSLMode,
	)
}

func getEnv(key, fallback string) string {
	if val, ok := os.LookupEnv(key); ok && strings.TrimSpace(val) != "" {
		return strings.TrimSpace(val)
	}
	return fallback
}

func getEnvInt(key string, fallback int) int {
	val := getEnv(key, "")
	if val == "" {
		return fallback
	}
	parsed, err := strconv.Atoi(val)
	if err != nil {
		return fallback
	}
	return parsed
}
