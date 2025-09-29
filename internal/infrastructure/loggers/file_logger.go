package loggers

import (
	"log/slog"
	"os"
)

type FileLogger struct {
	slog *slog.Logger
}

func NewFileLogger(path string) (*FileLogger, error) {
	f, err := os.OpenFile(path, os.O_APPEND|os.O_CREATE|os.O_WRONLY, 0o644)

	if err != nil {
		return nil, err
	}

	handler := slog.NewTextHandler(f, &slog.HandlerOptions{
		Level: slog.LevelDebug,
	})

	return &FileLogger{
		slog: slog.New(handler),
	}, nil
}

func (l *FileLogger) Debug(msg string) {
	l.slog.Debug(msg)
}
