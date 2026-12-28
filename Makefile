LINTER_TEST_SRC = linter_test.cpp jsonparser.cpp jsonlinter.cpp jsonformatter.cpp
LINTER_TEST_OBJ = $(LINTER_TEST_SRC:.cpp=.o)
LINTER_TEST_TARGET = linter_test

$(LINTER_TEST_TARGET): $(LINTER_TEST_SRC)
	$(CXX) $(CXXFLAGS) -o $@ $(LINTER_TEST_SRC)

CXX = g++
CXXFLAGS = -Wall -Werror -Wextra -Wpedantic -pedantic -pedantic-errors -std=c++17
LDFLAGS = 

SRC = main.cpp jsonparser.cpp jsonlinter.cpp jsonformatter.cpp
OBJ = $(SRC:.cpp=.o)
TARGET = jsonify

.PHONY: all clean test

all: $(TARGET)

test: $(LINTER_TEST_TARGET) $(TARGET)
	./$(LINTER_TEST_TARGET)
	@set -e; \
	tmp=$$(mktemp -d); \
	trap 'rm -rf "$$tmp"' EXIT; \
	printf '%s' '["line\nbreak"]' > "$$tmp/compact.json"; \
	printf '%s\n' '[' '  "line\nbreak"' ']' > "$$tmp/pretty.json"; \
	./$(TARGET) --format --compact --no-color "$$tmp/pretty.json" > "$$tmp/out"; \
	cmp "$$tmp/compact.json" "$$tmp/out"; \
	./$(TARGET) --format --no-color "$$tmp/compact.json" > "$$tmp/out"; \
	cmp "$$tmp/pretty.json" "$$tmp/out"

$(TARGET): $(OBJ)
	$(CXX) $(LDFLAGS) -o $@ $^

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	rm -f $(OBJ) $(TARGET)
