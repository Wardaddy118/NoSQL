namespace LibraryNoSqlDemo.Models
{
    public class Book
    {
        public Guid LibroId { get; set; }

        public string Codigo { get; set; } = string.Empty;

        public string Titulo { get; set; } = string.Empty;

        public string Autor { get; set; } = string.Empty;

        public string Categoria { get; set; } = string.Empty;

        public string Estado { get; set; } = string.Empty;

        public DateTime FechaCreacion { get; set; }
    }
}