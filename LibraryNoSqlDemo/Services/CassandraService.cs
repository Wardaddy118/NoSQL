using Cassandra;
using LibraryNoSqlDemo.Models;

namespace LibraryNoSqlDemo.Services
{
    public class CassandraService
    {
        private readonly Cassandra.ISession _session;

        public CassandraService()
        {
            var cluster = Cluster.Builder()
                .AddContactPoint("127.0.0.1")
                .WithPort(9042)
                .Build();

            _session = cluster.Connect("biblioteca_demo");
        }

        public List<Book> GetBooks()
        {
            var books = new List<Book>();

            var rows = _session.Execute(
                "SELECT libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion FROM libros"
            );

            foreach (var row in rows)
            {
                books.Add(MapBook(row));
            }

            return books;
        }

        public Book? GetBookById(Guid libroId)
        {
            var statement = new SimpleStatement(
                "SELECT libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion FROM libros WHERE libro_id = ?",
                libroId
            );

            var row = _session.Execute(statement).FirstOrDefault();

            return row == null ? null : MapBook(row);
        }

        public Book? GetBookByCodigo(string codigo)
        {
            var statement = new SimpleStatement(
                "SELECT libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion FROM libro_codigos WHERE codigo = ?",
                codigo
            );

            var row = _session.Execute(statement).FirstOrDefault();

            return row == null ? null : MapBook(row);
        }

        public void CreateBook(Book book)
        {
            var libroId = Guid.NewGuid();
            var fechaCreacion = DateTimeOffset.UtcNow;

            var insertLibros = new SimpleStatement(
                @"INSERT INTO libros 
                  (libro_id, codigo, titulo, autor, categoria, estado, fecha_creacion)
                  VALUES (?, ?, ?, ?, ?, ?, ?)",
                libroId,
                book.Codigo,
                book.Titulo,
                book.Autor,
                book.Categoria,
                book.Estado,
                fechaCreacion
            );

            var insertCodigo = new SimpleStatement(
                @"INSERT INTO libro_codigos
                  (codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion)
                  VALUES (?, ?, ?, ?, ?, ?, ?)",
                book.Codigo,
                libroId,
                book.Titulo,
                book.Autor,
                book.Categoria,
                book.Estado,
                fechaCreacion
            );

            _session.Execute(insertLibros);
            _session.Execute(insertCodigo);
        }

        public void UpdateBook(Book book)
        {
            var existingBook = GetBookById(book.LibroId);

            if (existingBook == null)
            {
                return;
            }

            var updateLibros = new SimpleStatement(
                @"UPDATE libros
                  SET codigo = ?, titulo = ?, autor = ?, categoria = ?, estado = ?
                  WHERE libro_id = ?",
                book.Codigo,
                book.Titulo,
                book.Autor,
                book.Categoria,
                book.Estado,
                book.LibroId
            );

            _session.Execute(updateLibros);

            if (existingBook.Codigo != book.Codigo)
            {
                var deleteOldCodigo = new SimpleStatement(
                    "DELETE FROM libro_codigos WHERE codigo = ?",
                    existingBook.Codigo
                );

                _session.Execute(deleteOldCodigo);
            }

            var upsertCodigo = new SimpleStatement(
                @"INSERT INTO libro_codigos
                  (codigo, libro_id, titulo, autor, categoria, estado, fecha_creacion)
                  VALUES (?, ?, ?, ?, ?, ?, ?)",
                book.Codigo,
                book.LibroId,
                book.Titulo,
                book.Autor,
                book.Categoria,
                book.Estado,
                existingBook.FechaCreacion
            );

            _session.Execute(upsertCodigo);
        }

        public void DeleteBook(Guid libroId)
        {
            var book = GetBookById(libroId);

            if (book == null)
            {
                return;
            }

            var deleteLibros = new SimpleStatement(
                "DELETE FROM libros WHERE libro_id = ?",
                libroId
            );

            var deleteCodigo = new SimpleStatement(
                "DELETE FROM libro_codigos WHERE codigo = ?",
                book.Codigo
            );

            _session.Execute(deleteLibros);
            _session.Execute(deleteCodigo);
        }

        private static Book MapBook(Row row)
        {
            return new Book
            {
                LibroId = row.GetValue<Guid>("libro_id"),
                Codigo = row.GetValue<string>("codigo"),
                Titulo = row.GetValue<string>("titulo"),
                Autor = row.GetValue<string>("autor"),
                Categoria = row.GetValue<string>("categoria"),
                Estado = row.GetValue<string>("estado"),
                FechaCreacion = row.GetValue<DateTimeOffset>("fecha_creacion").DateTime
            };
        }

        public List<Loan> GetLoansByBookId(Guid libroId)
        {
            var loans = new List<Loan>();

            var statement = new SimpleStatement(
                "SELECT libro_id, fecha_prestamo, estudiante, estado, notas FROM prestamos WHERE libro_id = ?",
                libroId
            );

            var rows = _session.Execute(statement);

            foreach (var row in rows)
            {
                loans.Add(new Loan
                {
                    LibroId = row.GetValue<Guid>("libro_id"),
                    FechaPrestamo = row.GetValue<DateTimeOffset>("fecha_prestamo").DateTime,
                    Estudiante = row.GetValue<string>("estudiante"),
                    Estado = row.GetValue<string>("estado"),
                    Notas = row.GetValue<string>("notas")
                });
            }

            return loans;
        }

        public void CreateLoan(Loan loan)
        {
            var statement = new SimpleStatement(
                @"INSERT INTO prestamos
          (libro_id, fecha_prestamo, estudiante, estado, notas)
          VALUES (?, ?, ?, ?, ?)",
                loan.LibroId,
                DateTimeOffset.UtcNow,
                loan.Estudiante,
                loan.Estado,
                loan.Notas
            );

            _session.Execute(statement);
        }
    }
}