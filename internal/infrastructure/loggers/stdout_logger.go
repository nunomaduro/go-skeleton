package loggers

import (
	"log/slog"
	"os"
)

type StdoutLogger struct {
	slog *slog.Logger
}

func NewStdoutLogger() *StdoutLogger {
	return &StdoutLogger{
		slog: slog.New(slog.NewTextHandler(os.Stdout, &slog.HandlerOptions{
			Level: slog.LevelDebug,
		})),
	}
}

func (l *StdoutLogger) Debug(msg string) {
	l.slog.Debug(msg)
}
