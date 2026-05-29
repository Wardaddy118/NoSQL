using LibraryNoSqlDemo.Models;
using LibraryNoSqlDemo.Services;
using Microsoft.AspNetCore.Mvc;

namespace LibraryNoSqlDemo.Controllers
{
    public class BooksController : Controller
    {
        private readonly CassandraService _cassandraService;

        public BooksController(CassandraService cassandraService)
        {
            _cassandraService = cassandraService;
        }

        public IActionResult Index()
        {
            var books = _cassandraService.GetBooks();
            return View(books);
        }

        public IActionResult Details(Guid id)
        {
            var libro = _cassandraService.GetBookById(id);

            if (libro == null)
            {
                return NotFound();
            }

            var prestamos = _cassandraService.GetLoansByBookId(id);

            var detalleLibro = new BookDetailsViewModel
            {
                Book = libro,
                Loans = prestamos,
                NewLoan = new Loan
                {
                    LibroId = id,
                    Estado = "Activo"
                }
            };

            return View(detalleLibro);
        }

        public IActionResult Create()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Create(Book book)
        {
            if (!ModelState.IsValid)
            {
                return View(book);
            }

            _cassandraService.CreateBook(book);
            return RedirectToAction(nameof(Index));
        }

        public IActionResult Edit(Guid id)
        {
            var book = _cassandraService.GetBookById(id);

            if (book == null)
            {
                return NotFound();
            }

            return View(book);
        }

        [HttpPost]
        public IActionResult Edit(Book book)
        {
            if (!ModelState.IsValid)
            {
                return View(book);
            }

            _cassandraService.UpdateBook(book);
            return RedirectToAction(nameof(Index));
        }

        public IActionResult Delete(Guid id)
        {
            var book = _cassandraService.GetBookById(id);

            if (book == null)
            {
                return NotFound();
            }

            return View(book);
        }

        [HttpPost]
        public IActionResult DeleteConfirmed(Guid id)
        {
            _cassandraService.DeleteBook(id);
            return RedirectToAction(nameof(Index));
        }

        public IActionResult SearchByCode(string codigo)
        {
            if (string.IsNullOrWhiteSpace(codigo))
            {
                return RedirectToAction(nameof(Index));
            }

            var libro = _cassandraService.GetBookByCodigo(codigo.Trim());

            if (libro == null)
            {
                TempData["SearchMessage"] = $"No se encontró ningún libro con el código {codigo}.";
                return RedirectToAction(nameof(Index));
            }

            return RedirectToAction(nameof(Details), new { id = libro.LibroId });
        }

        [HttpPost]
        public IActionResult CreateLoan(Loan loan)
        {
            if (loan.LibroId == Guid.Empty)
            {
                return RedirectToAction(nameof(Index));
            }

            _cassandraService.CreateLoan(loan);

            return RedirectToAction(nameof(Details), new { id = loan.LibroId });
        }

    }
}